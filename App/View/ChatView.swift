import Domain
import Library
import SwiftUI

/// AI会話のメインビュー
struct ChatView: View {
    @Environment(ServiceFactory.self) private var serviceFactory
    @Environment(DataStoreFactory.self) private var dataStoreFactory
    @State private var viewModel: ChatViewModel?
    @FocusState private var isInputFocused: Bool
    @State private var showSettings = false

    init() {
        // ViewModelはtask内で初期化
    }

    var body: some View {
        Group {
            if let viewModel {
                VStack(spacing: 0) {
                    // ヘッダー
                    headerView(viewModel: viewModel)

                    // チャット表示エリア
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                ForEach(viewModel.messages) { message in
                                    MessageBubbleView(message: message)
                                        .id(message.id)
                                }

                                // 最下部のアンカー
                                Color.clear
                                    .frame(height: 1)
                                    .id("bottom")
                            }
                            .padding()
                        }
                        .onChange(of: viewModel.messages.count) { _, _ in
                            // 新しいメッセージが追加されたら最下部にスクロール
                            withAnimation {
                                proxy.scrollTo("bottom", anchor: .bottom)
                            }
                        }
                    }

                    // 入力エリア
                    inputView(viewModel: viewModel)
                }
            } else {
                ProgressView("初期化中...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Theme.Surface.background)
        .alert("エラー", isPresented: Binding<Bool>(
            get: { viewModel?.showError ?? false },
            set: { if let vm = viewModel { vm.showError = $0 } }
        )) {
            Button("OK") {}
        } message: {
            Text(viewModel?.errorMessage ?? "")
        }
        .alert("権限が必要です", isPresented: Binding<Bool>(
            get: { viewModel?.showPermissionAlert ?? false },
            set: { if let vm = viewModel { vm.showPermissionAlert = $0 } }
        )) {
            Button("設定を開く") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("音声認識を使用するには、設定でマイクのアクセスを許可してください。")
        }
        .task {
            // ViewModelを初期化
            viewModel = ChatViewModel(
                speechRecognitionService: serviceFactory.speechRecognitionService,
                speechSynthesisService: serviceFactory.speechSynthesisService,
                anthropicAPIService: serviceFactory.anthropicAPIService,
                appSettingsDataStore: dataStoreFactory.appSettingsDataStore
            )

            await viewModel?.onAppear()

            // APIキーが設定されていない場合は設定画面を表示
            if await !(viewModel?.isAPIKeyConfigured() ?? true) {
                showSettings = true
            }
        }
        .sheet(isPresented: $showSettings) {
            NavigationView {
                SettingsView()
            }
        }
    }

    /// ヘッダービュー
    private func headerView(viewModel: ChatViewModel) -> some View {
        HStack {
            Text("AI アシスタント")
                .font(.title2)
                .bold()

            Spacer()

            // MCP接続状態とアクティビティ
            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(viewModel.isMCPConfigured ? Color.green : Color.gray)
                        .frame(width: 8, height: 8)

                    Text(viewModel.mcpUsageInfo)
                        .font(.caption)
                        .foregroundColor(viewModel.isMCPConfigured ? .primary : .secondary)
                }

                if !viewModel.lastMCPActivity.isEmpty {
                    Text(viewModel.lastMCPActivity)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }

            // 設定ボタン
            Button(action: {
                showSettings = true
            }) {
                Image(systemName: "gear")
                    .font(.title2)
                    .foregroundColor(Theme.ActiveAction.tint)
            }
        }
        .padding()
        .background(Theme.Surface.card)
        .shadow(color: Theme.Surface.separator.opacity(0.3), radius: 1)
    }

    /// 入力エリア
    private func inputView(viewModel: ChatViewModel) -> some View {
        HStack(spacing: 12) {
            // テキスト入力（デバッグ用）
            #if DEBUG
                TextField("メッセージを入力", text: Binding<String>(
                    get: { viewModel.inputText },
                    set: { viewModel.inputText = $0 }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .focused($isInputFocused)
                .onSubmit {
                    Task {
                        await viewModel.sendTextMessage()
                    }
                }
            #endif

            // 音声入力ボタン
            VoiceInputButton(
                isRecording: viewModel.isRecording,
                animationState: viewModel.voiceAnimationState,
                onTap: {
                    Task {
                        await viewModel.toggleVoiceInput()
                    }
                }
            )
            .frame(width: 60, height: 60)
        }
        .padding()
        .background(Theme.Surface.card)
        .shadow(color: Theme.Surface.separator.opacity(0.3), radius: 1)
    }
}

/// メッセージバブルビュー
private struct MessageBubbleView: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user {
                Spacer()
            }

            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(message.role == .user ?
                                Color(red: 0.85, green: 0.95, blue: 1.0) : // パステルブルー（ユーザー）
                                Color(red: 1.0, green: 0.93, blue: 0.85)) // パステルオレンジ（AI）
                    )
                    .foregroundColor(message.role == .user ?
                        Color(red: 0.2, green: 0.4, blue: 0.6) : // 濃いブルー（ユーザーテキスト）
                        Color(red: 0.7, green: 0.4, blue: 0.2)) // 暖色系ブラウン（AIテキスト）

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(Theme.Text.secondary)
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: message.role == .user ? .trailing : .leading)

            if message.role == .assistant {
                Spacer()
            }
        }
    }
}
