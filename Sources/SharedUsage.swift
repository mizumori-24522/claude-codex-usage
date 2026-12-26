import Foundation

/// Shares Claude's numbers between the user's own Macs through iCloud Drive, so one login is enough
/// to see them everywhere. Only the usage figures are written, never a token or an account name.
/// Each Mac writes its own file, so two Macs never overwrite each other or cause sync conflicts.
struct SharedUsage: Sendable {
    /// Older figures than this say little about now; the login error is more useful then.
    static let maxAge: TimeInterval = 12 * 3600

    var folder: URL
    var machine: String

    static let iCloudDrive = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)
    static var available: Bool { FileManager.default.fileExists(atPath: iCloudDrive.path) }

    /// This Mac's share. The id is random, and only tells the Macs' files apart.
    static let current: SharedUsage = {
        let key = "shareMachineID", d = UserDefaults.standard
        let id = d.string(forKey: key) ?? String(UUID().uuidString.prefix(8))
        d.set(id, forKey: key)
        return SharedUsage(folder: iCloudDrive.appendingPathComponent("ClaudeCodexUsage", isDirectory: true), machine: id)
    }()

    private var ownFile: URL { folder.appendingPathComponent("claude-\(machine).json") }

    func write(_ snapshot: UsageSnapshot) throws {
        var s = snapshot
        s.loginExpiresAt = nil   // says something about this Mac's login only
        // Never create the iCloud Drive folder itself: without it iCloud is off.
        guard FileManager.default.fileExists(atPath: folder.deletingLastPathComponent().path) else { return }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try JSONEncoder().encode(s).write(to: ownFile, options: .atomic)
    }

    func removeOwn() { try? FileManager.default.removeItem(at: ownFile) }

    /// The newest figures another Mac shared, if they are recent enough to be worth showing.
    func newestFromOthers(now: Date = Date()) -> UsageSnapshot? {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files
            .filter { $0.lastPathComponent.hasPrefix("claude-") && $0.pathExtension == "json"
                && $0.lastPathComponent != ownFile.lastPathComponent }
            .compactMap { file -> UsageSnapshot? in
                guard Self.download(file), let data = try? Data(contentsOf: file) else { return nil }
                return try? JSONDecoder().decode(UsageSnapshot.self, from: data)
            }
            .filter { now.timeIntervalSince($0.fetchedAt) < Self.maxAge }
            .max { $0.fetchedAt < $1.fetchedAt }
    }

    /// iCloud may keep only a placeholder on this Mac; ask for the contents and wait briefly.
    private static func download(_ file: URL) -> Bool {
        for attempt in 0..<20 {
            var url = file
            url.removeAllCachedResourceValues()
            let status = try? url.resourceValues(forKeys: [.ubiquitousItemDownloadingStatusKey]).ubiquitousItemDownloadingStatus
            guard status == .notDownloaded else { return true }
            if attempt == 0 { try? FileManager.default.startDownloadingUbiquitousItem(at: file) }
            Thread.sleep(forTimeInterval: 0.5)
        }
        return false
    }
}
