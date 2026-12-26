import Foundation

// Standalone checks in a temporary folder; iCloud itself is not touched.
// swiftc -swift-version 5 -parse-as-library Sources/Model.swift Sources/SharedUsage.swift \
//   Tests/SharedUsageChecks.swift -o /tmp/shared-usage-checks && /tmp/shared-usage-checks

@main
struct SharedUsageChecks {
    static func main() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("shared-usage-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        func snap(_ used: Double, age: TimeInterval) -> UsageSnapshot {
            UsageSnapshot(fiveHour: UsageWindow(utilization: used, resetsAt: nil),
                          fetchedAt: now.addingTimeInterval(-age), loginExpiresAt: now)
        }
        let folder = root.appendingPathComponent("share")
        let a = SharedUsage(folder: folder, machine: "A"), b = SharedUsage(folder: folder, machine: "B")
        let c = SharedUsage(folder: folder, machine: "C")
        func check(_ ok: Bool, _ what: String) { guard ok else { print("FAIL: \(what)"); exit(1) } }

        check(a.newestFromOthers(now: now) == nil, "nothing shared yet")
        try a.write(snap(10, age: 60))
        check(a.newestFromOthers(now: now) == nil, "a Mac never borrows its own figures")
        let seen = b.newestFromOthers(now: now)
        check(seen?.fiveHour?.utilization == 10, "another Mac sees them")
        check(seen?.loginExpiresAt == nil, "the login date is not shared")
        try b.write(snap(20, age: 30))
        check(c.newestFromOthers(now: now)?.fiveHour?.utilization == 20, "the newest wins")
        try Data("broken".utf8).write(to: folder.appendingPathComponent("claude-X.json"))
        check(c.newestFromOthers(now: now)?.fiveHour?.utilization == 20, "a broken file is skipped")
        b.removeOwn()
        check(c.newestFromOthers(now: now)?.fiveHour?.utilization == 10, "removed when switched off")
        check(c.newestFromOthers(now: now.addingTimeInterval(13 * 3600)) == nil, "old figures are ignored")
        try SharedUsage(folder: root.appendingPathComponent("off/share"), machine: "A").write(snap(1, age: 0))
        check(!FileManager.default.fileExists(atPath: root.appendingPathComponent("off").path), "iCloud off: nothing is created")
        print("shared usage checks passed")
    }
}
