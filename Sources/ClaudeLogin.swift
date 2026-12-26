import Foundation
import SwiftUI

/// Runs the official `claude auth login` for the user, so renewing the monthly login takes a button
/// instead of a terminal. The CLI opens the browser, receives the answer and stores the login itself;
/// this app never sees or handles the credentials.
@MainActor
final class ClaudeLogin: ObservableObject {
    static let shared = ClaudeLogin()

    @Published private(set) var waiting = false
    @Published private(set) var message: String?
    private var process: Process?

    func start() {
        guard !waiting else { return }
        message = nil
        guard let claude = Shell.findExecutable("claude") else {
            message = GaugeError.cliMissing.errorDescription
            return
        }
        let p = Process()
        p.executableURL = URL(fileURLWithPath: claude)
        p.arguments = ["auth", "login"]
        p.currentDirectoryURL = FileManager.default.temporaryDirectory
        p.environment = Shell.environment()
        p.standardInput = FileHandle.nullDevice
        p.standardOutput = FileHandle.nullDevice
        p.standardError = FileHandle.nullDevice
        p.terminationHandler = { finished in
            let ok = finished.terminationReason == .exit && finished.terminationStatus == 0
            Task { @MainActor in ClaudeLogin.shared.finish(finished, ok: ok) }
        }
        do { try p.run() } catch {
            message = "ログインを始められませんでした"
            return
        }
        process = p
        waiting = true
        // Don't wait forever for a browser page that was closed.
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(600))
            guard let self, self.process === p else { return }
            self.cancel()
        }
    }

    func cancel() {
        let p = process
        process = nil
        waiting = false
        p?.terminate()
    }

    private func finish(_ finished: Process, ok: Bool) {
        guard process === finished else { return }   // cancelled
        process = nil
        waiting = false
        message = ok ? nil : "ログインを完了できませんでした。もう一度お試しください"
        if ok { UsageStore.shared.refreshAfterLogin() }
    }
}

/// The button, and what to do in the browser while it is open.
struct ClaudeLoginButton: View {
    var title = "ログインを更新"
    @ObservedObject private var login = ClaudeLogin.shared

    var body: some View {
        if login.waiting {
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Button("キャンセル") { login.cancel() }
            }
            .controlSize(.small)
        } else {
            Button(title) { login.start() }.controlSize(.small).fixedSize()
        }
    }
}

struct ClaudeLoginHint: View {
    @ObservedObject private var login = ClaudeLogin.shared

    var body: some View {
        if let text = login.waiting ? "ブラウザで「承認」を押すと完了します" : login.message {
            Text(text)
                .font(.system(size: 10))
                .foregroundStyle(login.waiting ? AnyShapeStyle(.secondary) : AnyShapeStyle(.orange))
        }
    }
}

/// Shown in the usage tab when Claude's login has run out or is about to.
struct ClaudeLoginBanner: View {
    @ObservedObject var store: UsageStore

    var body: some View {
        if store.claudeNeedsLogin {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text("🔑 Claude のログイン").font(.system(size: 11.5, weight: .medium))
                    Spacer()
                    ClaudeLoginButton()
                }
                ClaudeLoginHint()
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(.orange.opacity(0.14)))
        }
    }
}
