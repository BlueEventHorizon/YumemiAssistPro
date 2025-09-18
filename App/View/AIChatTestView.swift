import Domain
import SwiftUI

/// AI会話テスト画面
struct AIChatTestView: View {
    @State private var viewModel: AIChatTestViewModel?
    @State private var apiKey: String = ""
    @State private var showingAPIKeyAlert = false
    @Environment(ServiceFactory.self) private var serviceFactory

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // ステータス表示
                statusSection

                // 会話履歴
                chatHistorySection

                // 操作ボタン
                controlSection

                // エラー表示
                if let errorMessage = viewModel?.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                        .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle("AI会話テスト")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("クリア") {
                        viewModel?.clearHistory()
                    }
                }
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = AIChatTestViewModel(
                    speechRecognitionService: serviceFactory.speechRecognitionService,
                    speechSynthesisService: serviceFactory.speechSynthesisService,
                    anthropicAPIService: serviceFactory.anthropicAPIService
                )
            }
        }
        .alert("APIキーを設定", isPresented: $showingAPIKeyAlert) {
            TextField("Anthropic APIキー", text: $apiKey)
                .textFieldStyle(.roundedBorder)
            Button("設定") {
                setAPIKey()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            Text("Anthropic APIキーを入力してください")
        }
    }

    // MARK: - View Components

    /// ステータス表示セクション
    private var statusSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("音声認識", systemImage: "mic.fill")
                Spacer()
                Text(viewModel?.speechPermissionStatus ?? "未確認")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack {
                Label("APIキー", systemImage: "key.fill")
                Spacer()
                Text(viewModel?.isAPIKeyConfigured == true ? "設定済み" : "未設定")
                    .font(.caption)
                    .foregroundColor(viewModel?.isAPIKeyConfigured == true ? .green : .red)
            }

            HStack {
                Label("状態", systemImage: "circle.fill")
                    .symbolRenderingMode(.multicolor)
                    .foregroundColor(stateColor)
                Spacer()
                Text(stateText)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
        .padding(.horizontal)
    }

    /// 会話履歴セクション
    private var chatHistorySection: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array((viewModel?.chatHistory ?? []).enumerated()), id: \.offset) { index, chat in
                        HStack {
                            if chat.role == "user" {
                                Spacer()
                                messageView(chat.message, isUser: true)
                                    .id(index)
                            } else {
                                messageView(chat.message, isUser: false)
                                    .id(index)
                                Spacer()
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(maxHeight: 400)
            .background(Color.gray.opacity(0.05))
            .cornerRadius(10)
            .padding(.horizontal)
            .onChange(of: viewModel?.chatHistory.count ?? 0) { _ in
                if let count = viewModel?.chatHistory.count, count > 0 {
                    withAnimation {
                        proxy.scrollTo(count - 1, anchor: .bottom)
                    }
                }
            }
        }
    }

    /// メッセージビュー
    private func messageView(_ message: String, isUser: Bool) -> some View {
        Text(message)
            .padding(10)
            .background(isUser ? Color.blue : Color.gray.opacity(0.3))
            .foregroundColor(isUser ? .white : .primary)
            .cornerRadius(10)
            .frame(maxWidth: 250, alignment: isUser ? .trailing : .leading)
    }

    /// 操作ボタンセクション
    private var controlSection: some View {
        VStack(spacing: 15) {
            // 音声入力ボタン
            Button(action: {
                if viewModel?.state == .listening {
                    viewModel?.stopListening()
                } else {
                    startListening()
                }
            }) {
                HStack {
                    Image(systemName: viewModel?.state == .listening ? "stop.fill" : "mic.fill")
                        .font(.title2)
                    Text(viewModel?.state == .listening ? "停止" : "音声入力開始")
                        .font(.headline)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel?.state == .listening ? Color.red : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
            .disabled(viewModel?.state == .processing || viewModel?.state == .speaking)

            // 権限リクエストボタン（権限がない場合のみ表示）
            if viewModel?.speechPermissionStatus != "音声認識の権限が許可されています" {
                Button(action: {
                    viewModel?.requestPermissions()
                }) {
                    HStack {
                        Image(systemName: "shield.fill")
                        Text("音声認識の権限をリクエスト")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }

            // APIキー設定ボタン（未設定の場合のみ表示）
            if viewModel?.isAPIKeyConfigured != true {
                Button(action: {
                    showingAPIKeyAlert = true
                }) {
                    HStack {
                        Image(systemName: "key.fill")
                        Text("APIキーを設定")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Helper Methods

    /// 状態に応じた色を返す
    private var stateColor: Color {
        switch viewModel?.state ?? .idle {
        case .idle:
            .gray
        case .listening:
            .red
        case .processing:
            .orange
        case .speaking:
            .green
        }
    }

    /// 状態に応じたテキストを返す
    private var stateText: String {
        switch viewModel?.state ?? .idle {
        case .idle:
            "待機中"
        case .listening:
            "音声認識中..."
        case .processing:
            "AI処理中..."
        case .speaking:
            "音声合成中..."
        }
    }

    /// 音声入力を開始
    private func startListening() {
        if viewModel?.isAPIKeyConfigured != true {
            showingAPIKeyAlert = true
            return
        }
        viewModel?.startListening()
    }

    /// APIキーを設定
    private func setAPIKey() {
        // 実際の実装では、環境変数やKeychainに保存する必要があります
        // ここでは一時的にProcessInfoに設定（実際には動作しません）
        // TODO: Keychain実装後に修正
        viewModel?.setErrorMessage("APIキー設定機能は未実装です。環境変数 ANTHROPIC_API_KEY を設定してください。")
    }
}

// MARK: - Preview

#if DEBUG
    struct AIChatTestView_Previews: PreviewProvider {
        static var previews: some View {
            AIChatTestView()
        }
    }
#endif
