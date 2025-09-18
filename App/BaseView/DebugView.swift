import Domain
import SwiftUI

/// デバッグ画面
struct DebugView: View {
    var body: some View {
        NavigationView {
            List {
                Section("音声機能") {
                    NavigationLink(destination: SpeechTestView()) {
                        Label("音声認識・合成テスト", systemImage: "mic.fill")
                    }

                    NavigationLink(destination: AIChatTestView()) {
                        Label("AI会話テスト", systemImage: "message.fill")
                    }
                }

                Section("API設定") {
                    NavigationLink(destination: APITestDebugView()) {
                        Label("API接続テスト", systemImage: "network")
                    }
                }

                Section("情報") {
                    HStack {
                        Text("ビルド環境")
                        Spacer()
                        Text(buildConfiguration)
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("バージョン")
                        Spacer()
                        Text(appVersion)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("デバッグ")
        }
    }

    // MARK: - Helper Properties

    private var buildConfiguration: String {
        #if DEBUG
            return "Debug"
        #else
            return "Release"
        #endif
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
        return "\(version) (\(build))"
    }
}

// MARK: - ViewModifier for Debug Menu

/// デバッグを表示するためのViewModifier
struct DebugMenuViewModifier: ViewModifier {
    @State private var showingDebugMenu = false

    func body(content: Content) -> some View {
        content
            .onShake {
                #if DEBUG
                    showingDebugMenu = true
                #endif
            }
            .sheet(isPresented: $showingDebugMenu) {
                DebugView()
            }
    }
}

// MARK: - Shake Detection Extension

extension View {
    /// デバッグを有効にする
    func debugMenu() -> some View {
        modifier(DebugMenuViewModifier())
    }
}

// MARK: - Shake Gesture Detection

extension UIWindow {
    override open func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        super.motionEnded(motion, with: event)
        if motion == .motionShake {
            NotificationCenter.default.post(name: .deviceDidShake, object: nil)
        }
    }
}

extension Notification.Name {
    static let deviceDidShake = Notification.Name("deviceDidShake")
}

struct ShakeDetector: ViewModifier {
    let onShake: () -> Void

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
                onShake()
            }
    }
}

extension View {
    func onShake(perform action: @escaping () -> Void) -> some View {
        modifier(ShakeDetector(onShake: action))
    }
}
