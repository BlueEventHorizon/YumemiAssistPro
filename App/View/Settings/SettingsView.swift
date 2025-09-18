import Domain
import Library
import SwiftUI

/// 設定画面
struct SettingsView: View {
    @Environment(ServiceFactory.self) private var serviceFactory
    @Environment(DataStoreFactory.self) private var dataStoreFactory
    @State private var viewModel: SettingsViewModel
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss

    private enum Field {
        case apiKey
        case serverURL
    }

    init() {
        // 一時的にnilで初期化（taskで正しく初期化される）
        self._viewModel = State(initialValue: SettingsViewModel(appSettingsDataStore: nil))
    }

    var body: some View {
        NavigationStack {
            Form {
                // Anthropic API設定セクション
                Section {
                    SecureField("APIキー", text: $viewModel.apiKeyInput)
                        .focused($focusedField, equals: .apiKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)

                    if !viewModel.currentAPIKey.isEmpty {
                        HStack {
                            Text("現在の設定")
                                .foregroundColor(Theme.Text.secondary)
                            Spacer()
                            Text(viewModel.maskedAPIKey)
                                .font(.caption)
                                .foregroundColor(Theme.Text.secondary)
                        }
                    }
                } header: {
                    Text("Anthropic API")
                } footer: {
                    Text("ClaudeのAPIキーを入力してください。キーは安全に暗号化されて保存されます。")
                        .font(.caption)
                }

                // 音声設定セクション
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("音声速度")
                            Spacer()
                            Text(String(format: "%.1fx", viewModel.speechRateInput))
                                .foregroundColor(Theme.Text.secondary)
                        }

                        Slider(value: $viewModel.speechRateInput, in: SpeechConstants.minSpeechRate...SpeechConstants.maxSpeechRate, step: SpeechConstants.speechRateStep)
                            .tint(Theme.ActiveAction.tint)

                        HStack {
                            Text("遅い")
                                .font(.caption)
                                .foregroundColor(Theme.Text.secondary)
                            Spacer()
                            Text("標準")
                                .font(.caption)
                                .foregroundColor(Theme.Text.secondary)
                            Spacer()
                            Text("速い")
                                .font(.caption)
                                .foregroundColor(Theme.Text.secondary)
                        }
                    }
                } header: {
                    Text("音声設定")
                } footer: {
                    Text("音声合成の速度を調整できます。0.5xがデフォルト速度です。")
                        .font(.caption)
                }

                // MCP設定セクション
                Section {
                    TextField("サーバーURL（オプション）", text: $viewModel.mcpServerURLInput)
                        .focused($focusedField, equals: .serverURL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .keyboardType(.URL)

                    TextField("サーバー名（オプション）", text: $viewModel.mcpServerNameInput)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(viewModel.mcpServerURLInput.isEmpty && viewModel.currentMCPServerURL == nil)

                    SecureField("認証トークン（オプション）", text: $viewModel.mcpAuthTokenInput)
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .disabled(viewModel.mcpServerURLInput.isEmpty && viewModel.currentMCPServerURL == nil)

                } header: {
                    Text("MCP設定（オプション）")
                } footer: {
                    Text("MCPサーバーに接続する場合は設定してください。サーバー名は任意の識別名を指定できます。認証トークンはOAuth認証を使用する場合に必要です。")
                        .font(.caption)
                }

                // 保存ボタン
                Section {
                    Button(action: {
                        Task {
                            await viewModel.saveSettings()
                        }
                    }) {
                        HStack {
                            Spacer()
                            if viewModel.isSaving {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle())
                                    .scaleEffect(0.8)
                            } else {
                                Text("保存")
                                    .fontWeight(.medium)
                            }
                            Spacer()
                        }
                    }
                    .disabled(viewModel.isSaving || !viewModel.hasChanges)

                    // 設定をクリア
                    Button(role: .destructive, action: {
                        viewModel.showClearConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("設定をクリア")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
            .alert("エラー", isPresented: $viewModel.showError) {
                Button("OK") {}
            } message: {
                Text(viewModel.errorMessage)
            }
            .alert("設定をクリア", isPresented: $viewModel.showClearConfirmation) {
                Button("キャンセル", role: .cancel) {}
                Button("クリア", role: .destructive) {
                    Task {
                        await viewModel.clearSettings()
                    }
                }
            } message: {
                Text("すべての設定をクリアしますか？この操作は取り消せません。")
            }
            .alert("保存完了", isPresented: $viewModel.showSaveSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("設定を保存しました")
            }
        }
        .task {
            // DataStoreFactoryから正しいDataStoreでViewModelを再初期化
            viewModel = SettingsViewModel(appSettingsDataStore: dataStoreFactory.appSettingsDataStore)
            await viewModel.loadSettings()
        }
    }
}
