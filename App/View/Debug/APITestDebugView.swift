import Domain
import SwiftUI
import Tools

/// API接続テストデバッグ画面
struct APITestDebugView: View {
    @Environment(ServiceFactory.self) private var serviceFactory
    @Environment(DataStoreFactory.self) private var dataStoreFactory
    @State private var testResults: [APITestResult] = []
    @State private var isTesting = false
    @State private var testMessage = "36協定について簡単に教えてください"
    @State private var maskedAPIKey = "読み込み中..."
    @State private var mcpServerURL: String? = nil
    @State private var mcpServerName: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 環境変数の状態
                environmentSection

                Divider()

                // 接続テスト
                testSection

                // テスト結果
                if !testResults.isEmpty {
                    Divider()
                    resultsSection
                }
            }
            .padding()
        }
        .navigationTitle("API接続テスト")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await loadConfiguration()
        }
    }

    // MARK: - Environment Section

    private var environmentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("設定")
                .font(.headline)

            // Anthropic API Key
            VStack(alignment: .leading, spacing: 4) {
                Text("ANTHROPIC_API_KEY")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Text(maskedAPIKey)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(maskedAPIKey == "未設定" ? Color.red.opacity(0.1) : Color.green.opacity(0.1))
                    .cornerRadius(8)
            }

            // MCP Server URL
            VStack(alignment: .leading, spacing: 4) {
                Text("MCP Server URL")
                    .font(.caption)
                    .foregroundColor(.secondary)

                let url = mcpServerURL ?? ""
                Text(url.isEmpty ? "未設定" : url)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(url.isEmpty ? Color.orange.opacity(0.1) : Color.green.opacity(0.1))
                    .cornerRadius(8)
            }

            // MCP Server Name
            VStack(alignment: .leading, spacing: 4) {
                Text("MCP Server Name")
                    .font(.caption)
                    .foregroundColor(.secondary)

                let name = mcpServerName ?? ""
                Text(name.isEmpty ? "未設定" : name)
                    .font(.system(.body, design: .monospaced))
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(name.isEmpty ? Color.orange.opacity(0.1) : Color.green.opacity(0.1))
                    .cornerRadius(8)
            }
        }
    }

    // MARK: - Test Section

    private var testSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("接続テスト")
                .font(.headline)

            // テストメッセージ入力
            VStack(alignment: .leading, spacing: 4) {
                Text("テストメッセージ")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField("APIに送信するメッセージ", text: $testMessage, axis: .vertical)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .lineLimit(2...4)
            }

            Button(action: runTests) {
                HStack {
                    if isTesting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle())
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "network")
                    }
                    Text(isTesting ? "テスト中..." : "実際にAPIを呼び出す")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isTesting || testMessage.isEmpty)
        }
    }

    // MARK: - Results Section

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("テスト結果")
                .font(.headline)

            ForEach(testResults) { result in
                HStack(alignment: .top) {
                    Image(systemName: result.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(result.isSuccess ? .green : .red)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(result.name)
                            .font(.subheadline)

                        Text(result.message)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    Spacer()
                }
                .padding(.vertical, 4)
            }
        }
    }

    // MARK: - Helper Methods

    private func loadConfiguration() async {
        // AnthropicAPIServiceから設定を取得
        maskedAPIKey = await serviceFactory.anthropicAPIService.getMaskedAPIKey()

        // AppSettingsDataStoreから直接MCP設定を取得
        mcpServerURL = await dataStoreFactory.appSettingsDataStore.mcpServerURL
        mcpServerName = await dataStoreFactory.appSettingsDataStore.mcpServerName

        // MCPサーバーの設定があるかログ出力
        if let serverURL = mcpServerURL, !serverURL.isEmpty {
            logger.info("MCP設定: URL=\(serverURL), Name=\(mcpServerName ?? "デフォルト")")
        }
    }

    private func runTests() {
        isTesting = true
        testResults.removeAll()

        // 非同期でテストを実行
        Task {
            // Anthropic API キーのチェック
            let isAPIKeyConfigured = await serviceFactory.anthropicAPIService.isAPIKeyConfigured()

            await MainActor.run {
                testResults.append(APITestResult(
                    name: "APIキー設定",
                    isSuccess: isAPIKeyConfigured,
                    message: isAPIKeyConfigured ? "APIキーが設定されています" : "APIキーが設定されていません"
                ))
            }

            // 少し遅延を入れて順次表示
            try? await Task.sleep(nanoseconds: 300_000_000)

            // 実際にAPIを呼び出す
            await MainActor.run {
                testResults.append(APITestResult(
                    name: "API呼び出し",
                    isSuccess: false,
                    message: "呼び出し中..."
                ))
            }

            do {
                // AnthropicAPIServiceを使って実際にAPIを呼び出す
                let response = try await serviceFactory.anthropicAPIService.sendMessage(
                    testMessage,
                    context: nil
                )

                await MainActor.run {
                    // 成功した場合、最後の結果を更新
                    if testResults.count >= 2 {
                        testResults[1] = APITestResult(
                            name: "API呼び出し",
                            isSuccess: true,
                            message: "成功: \(response.text.prefix(100))..."
                        )
                    }

                    // トークン数も表示
                    testResults.append(APITestResult(
                        name: "使用トークン数",
                        isSuccess: true,
                        message: "\(response.tokenCount) トークン"
                    ))
                }
            } catch {
                await MainActor.run {
                    // エラーの場合、最後の結果を更新
                    if testResults.count >= 2 {
                        testResults[1] = APITestResult(
                            name: "API呼び出し",
                            isSuccess: false,
                            message: "エラー: \(error.localizedDescription)"
                        )
                    }
                }
            }

            await MainActor.run {
                isTesting = false
            }
        }
    }
}

// MARK: - API Test Result

struct APITestResult: Identifiable {
    let id = UUID()
    let name: String
    let isSuccess: Bool
    let message: String
}
