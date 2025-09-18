import Foundation
import Tools

// MARK: - Service Implementation

/// ChatServiceサービスの実装
public actor ChatService: ChatServiceType {
    private let apiClient: ChatAPIClientType
    private var config: ChatConfigType
    private var chatHistory: [ChatMessage] = []

    public init(
        config: ChatConfigType,
        apiClient: ChatAPIClientType
    ) {
        // DI: APIクライアントを注入（必須パラメータ）
        self.apiClient = apiClient
        self.config = config
        logger.trace("\(#function)")
    }

    public func sendMessage(_ message: String, context: ChatContext?) async throws -> ChatResponse {
        // 設定からAPIキーを取得
        let apiKey = await config.apiKey
        guard !apiKey.isEmpty else {
            throw ChatAPIError.apiKeyNotConfigured
        }

        // 会話履歴の更新（コンテキストが提供されていない場合のみ）
        if context == nil {
            let userMessage = ChatMessage(role: .user, content: message)
            chatHistory.append(userMessage)
        }

        // コンテキストの準備
        let fullContext = await prepareContext(with: context)

        // MCPコンテキストの準備（必要な場合）
        let mcpContextToUse: MCPContext? = if let existingContext = context?.mcpContext {
            existingContext
        } else {
            await createMCPContextFromSettings()
        }

        // MCPコンテキストの使用状況をログ出力
        if mcpContextToUse != nil {
            logger.info("MCPコンテキストを使用してAPIリクエストを送信します")
        } else {
            logger.info("MCPコンテキストなしでAPIリクエストを送信します")
        }

        // API呼び出し
        do {
            let response = try await apiClient.sendMessage(
                messages: fullContext.messages,
                mcpContext: mcpContextToUse,
                apiKey: apiKey
            )

            // アシスタントの応答を履歴に追加（コンテキストが提供されていない場合のみ）
            if context == nil {
                let assistantMessage = ChatMessage(
                    role: .assistant,
                    content: response.text
                )
                chatHistory.append(assistantMessage)
            }

            logger.info("API応答受信: \(response.text.prefix(50))...")

            // MCPコンテキスト使用の結果をログ出力
            if mcpContextToUse != nil {
                logger.info("MCPコンテキストを使用したAPIリクエストが完了しました")
            }

            return response
        } catch {
            // エラーハンドリング
            if let apiError = error as? ChatAPIError {
                throw apiError
            } else {
                throw ChatAPIError.networkError(error.localizedDescription)
            }
        }
    }

    public func streamMessage(_ message: String, context: ChatContext?) async throws -> AsyncThrowingStream<String, Error> {
        // 設定からAPIキーを取得
        let apiKey = await config.apiKey
        guard !apiKey.isEmpty else {
            throw ChatAPIError.apiKeyNotConfigured
        }

        // 会話履歴の更新（コンテキストが提供されていない場合のみ）
        if context == nil {
            let userMessage = ChatMessage(role: .user, content: message)
            chatHistory.append(userMessage)
        }

        // コンテキストの準備
        let fullContext = await prepareContext(with: context)

        // MCPコンテキストの準備（必要な場合）
        let mcpContextToUse: MCPContext? = if let existingContext = context?.mcpContext {
            existingContext
        } else {
            await createMCPContextFromSettings()
        }

        // MCPコンテキストの使用状況をログ出力
        if mcpContextToUse != nil {
            logger.info("MCPコンテキストを使用してAPIリクエストを送信します（ストリーミング）")
        } else {
            logger.info("MCPコンテキストなしでAPIリクエストを送信します（ストリーミング）")
        }

        // ストリーミングAPI呼び出し
        let stream = try await apiClient.streamMessage(
            messages: fullContext.messages,
            mcpContext: mcpContextToUse,
            apiKey: apiKey
        )

        // レスポンスを蓄積してアシスタントメッセージを作成
        return AsyncThrowingStream { continuation in
            Task {
                var accumulatedText = ""

                do {
                    for try await chunk in stream {
                        accumulatedText += chunk
                        continuation.yield(chunk)
                    }

                    // 完全なレスポンスを履歴に追加（コンテキストが提供されていない場合のみ）
                    if context == nil, !accumulatedText.isEmpty {
                        let assistantMessage = ChatMessage(
                            role: .assistant,
                            content: accumulatedText
                        )
                        await self.chatHistory.append(assistantMessage)
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    public func resetContext() async {
        chatHistory.removeAll()
        logger.info("会話コンテキストをリセットしました")
    }

    public func isAPIKeyConfigured() async -> Bool {
        let apiKey = await config.apiKey
        return !apiKey.isEmpty
    }

    public func getMaskedAPIKey() async -> String {
        let apiKey = await config.apiKey
        guard !apiKey.isEmpty else {
            return "未設定"
        }

        // APIキーをマスク表示
        let key = apiKey
        if key.count > 8 {
            let prefix = String(key.prefix(4))
            let suffix = String(key.suffix(4))
            return "\(prefix)...\(suffix)"
        } else {
            return key
        }
    }

    /// 設定情報を更新
    public func updateConfig(_ newConfig: ChatConfigType) async {
        self.config = newConfig
        logger.info("Anthropic API設定が更新されました")
    }

    // MARK: - Private Methods

    private func prepareContext(with context: ChatContext?) async -> ChatContext {
        // コンテキストが提供されていない場合は、サービス内部の履歴を使用
        guard let context else {
            // 最新の20メッセージのみを保持（メモリ管理）
            let messages = chatHistory.count > 20 ? Array(chatHistory.suffix(20)) : chatHistory
            return ChatContext(
                messages: messages,
                mcpContext: nil
            )
        }

        // コンテキストが提供されている場合は、それをそのまま使用（重複を避ける）
        var messages = context.messages

        // 最新の20メッセージのみを保持（メモリ管理）
        if messages.count > 20 {
            messages = Array(messages.suffix(20))
        }

        return ChatContext(
            messages: messages,
            mcpContext: context.mcpContext
        )
    }

    private func createMCPContextFromSettings() async -> MCPContext? {
        // MCP設定を設定情報から取得
        guard let serverURL = await config.mcpServerURL, !serverURL.isEmpty else {
            logger.info("MCP設定が見つかりません")
            return nil
        }

        // サーバー名を決定（設定されていない場合はURLから抽出）
        let serverName = await config.mcpServerName ?? extractServerName(from: serverURL)

        // MCPコネクタ用のパラメータを設定
        var parameters: [String: String] = [
            "server_name": serverName
        ]

        if let authToken = await config.mcpAuthToken {
            parameters["authorization_token"] = authToken
        }

        logger.info("MCPコンテキストを作成しました")
        logger.info("サーバー名: \(serverName), URL: \(serverURL)")
        return MCPContext(
            serverURL: serverURL,
            transportType: nil, // MCPコネクタではトランスポートタイプは不要
            parameters: parameters
        )
    }

    /// サーバーURLからサーバー名を抽出
    private func extractServerName(from url: String) -> String {
        if let host = URL(string: url)?.host {
            // ホスト名の最初の部分をサーバー名として使用
            return host.components(separatedBy: ".").first ?? "mcp-server"
        }
        return "mcp-server"
    }
}
