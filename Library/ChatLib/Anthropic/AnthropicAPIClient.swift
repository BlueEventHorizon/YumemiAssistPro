import Foundation
import Tools

/// Anthropic API クライアントの実装
final class AnthropicAPIClient: ChatAPIClientType, Sendable {
    /// APIのベースURL
    private let baseURL = "https://api.anthropic.com/v1"

    /// HTTPセッション
    private let session: URLSession

    /// APIバージョン
    private let apiVersion = "2023-06-01"

    /// モデル名
    private let model = "claude-3-5-sonnet-20241022"

    /// MCPコネクタベータバージョン
    private let mcpBetaVersion = "mcp-client-2025-04-04"

    /// システムプロンプト
    private let systemPrompt: String

    init(
        session: URLSession = .shared,
        systemPrompt: String = "あなたは、株式会社ゆめみの様々なことを説明するアシスタントです。日本語で応答してください。"
    ) {
        self.session = session
        self.systemPrompt = systemPrompt
    }

    func sendMessage(
        messages: [ChatMessage],
        mcpContext: MCPContext?,
        apiKey: String
    ) async throws -> ChatResponse {
        // リクエストの構築
        guard let request = buildRequest(
            messages: messages,
            mcpContext: mcpContext,
            apiKey: apiKey
        ) else {
            throw ChatAPIError.invalidRequest("リクエストの構築に失敗しました")
        }

        // API呼び出し
        do {
            let (data, response) = try await session.data(for: request)

            // HTTPレスポンスの確認
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ChatAPIError.networkError("無効なレスポンス")
            }

            // ステータスコードの確認
            switch httpResponse.statusCode {
            case 200...299:
                // 成功
                return try parseResponse(data)
            case 401:
                throw ChatAPIError.apiKeyNotConfigured
            case 429:
                throw ChatAPIError.rateLimitExceeded
            case 400...499:
                let errorMessage = parseErrorMessage(data)
                throw ChatAPIError.invalidRequest(errorMessage ?? "クライアントエラー")
            case 500...599:
                let errorMessage = parseErrorMessage(data)
                throw ChatAPIError.serverError(errorMessage ?? "サーバーエラー")
            default:
                throw ChatAPIError.networkError("予期しないステータスコード: \(httpResponse.statusCode)")
            }
        } catch let error as ChatAPIError {
            throw error
        } catch {
            throw ChatAPIError.networkError(error.localizedDescription)
        }
    }

    // MARK: - Private Methods

    private func buildRequest(
        messages: [ChatMessage],
        mcpContext: MCPContext?,
        apiKey: String
    ) -> URLRequest? {
        guard let url = URL(string: "\(baseURL)/messages") else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        // ヘッダーの設定
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")

        // MCPコンテキストがある場合はベータヘッダーを追加
        request.setValue(mcpBetaVersion, forHTTPHeaderField: "anthropic-beta")

        // ボディの構築
        let body = buildRequestBody(messages: messages, mcpContext: mcpContext)

        do {
            // request.httpBody = try JSONSerialization.data(withJSONObject: body, options: .prettyPrinted)
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            // デバッグ用にリクエストボディをログ出力
            if let bodyString = String(data: request.httpBody!, encoding: .utf8) {
                logger.debug("APIリクエストボディ: \(bodyString)")
            }

            return request
        } catch {
            logger.error("リクエストボディのシリアライズエラー: \(error)")
            return nil
        }
    }

    private func buildRequestBody(
        messages: [ChatMessage],
        mcpContext: MCPContext?
    ) -> [String: Any] {
        // メッセージの変換
        let apiMessages = messages.map { message in
            [
                "role": message.role.anthropicAPIString,
                "content": message.content
            ]
        }

        var body: [String: Any] = [
            "model": model,
            "messages": apiMessages,
            "max_tokens": 1_024,
            // "temperature": 0.7,
            "system": systemPrompt,
            "stream": false // デフォルトは非ストリーミング
        ]

        // MCPコンテキストがある場合はmcp_serversパラメータを追加
        if let mcpContext, let serverURL = mcpContext.serverURL {
            logger.info("MCPコネクタを使用してMCPサーバーに接続します")
            logger.info("MCPサーバーURL: \(serverURL)")

            logger.info("MCPコンテキストパラメータ: \(mcpContext.parameters)")
            let serverName = mcpContext.parameters["server_name"] ?? "mcp-server"
            logger.info("MCPサーバー名: \(serverName) (デフォルト使用: \(mcpContext.parameters["server_name"] == nil))")

            var mcpServer: [String: Any] = [
                "name": serverName,
                "url": serverURL,
                "type": "url"
            ]

            // 認証トークンがある場合は追加
            if let authToken = mcpContext.parameters["authorization_token"] {
                mcpServer["authorization_token"] = authToken
            }

            body["mcp_servers"] = [mcpServer]
            logger.info("MCPサーバー設定を追加しました: \([mcpServer])")
        } else {
            logger.info("MCPコンテキストが提供されていません")
        }

        return body
    }

    private func parseResponse(_ data: Data) throws -> ChatResponse {
        do {
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw ChatAPIError.invalidRequest("無効なJSONレスポンス")
            }

            // コンテンツの取得
            guard let content = json["content"] as? [[String: Any]],
                  let firstContent = content.first,
                  let text = firstContent["text"] as? String else {
                throw ChatAPIError.invalidRequest("レスポンスにテキストが含まれていません")
            }

            // 使用トークン数の取得
            let usage = json["usage"] as? [String: Any]
            let outputTokens = usage?["output_tokens"] as? Int ?? 0

            // MCP関連の技術的な内容を除去してユーザー向けのテキストを抽出
            let cleanText = text

            return ChatResponse(
                text: cleanText,
                tokenCount: outputTokens
            )
        } catch let error as ChatAPIError {
            throw error
        } catch {
            logger.error("レスポンスパースエラー: \(error)")
            throw ChatAPIError.invalidRequest("レスポンスの解析に失敗しました")
        }
    }

    private func parseErrorMessage(_ data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any],
              let message = error["message"] as? String else {
            return nil
        }
        return message
    }

    // MARK: - Streaming Methods

    func streamMessage(
        messages: [ChatMessage],
        mcpContext: MCPContext?,
        apiKey: String
    ) async throws -> AsyncThrowingStream<String, Error> {
        // リクエストの構築（ストリーミング用）
        guard let request = buildStreamingRequest(
            messages: messages,
            mcpContext: mcpContext,
            apiKey: apiKey
        ) else {
            throw ChatAPIError.invalidRequest("リクエストの構築に失敗しました")
        }

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    let (bytes, response) = try await session.bytes(for: request)

                    // HTTPレスポンスの確認
                    guard let httpResponse = response as? HTTPURLResponse else {
                        continuation.finish(throwing: ChatAPIError.networkError("無効なレスポンス"))
                        return
                    }

                    guard httpResponse.statusCode == 200 else {
                        continuation.finish(throwing: ChatAPIError.networkError("ステータスコード: \(httpResponse.statusCode)"))
                        return
                    }

                    for try await line in bytes.lines {
                        // SSEフォーマットの処理
                        if line.hasPrefix("data: ") {
                            let jsonString = String(line.dropFirst(6))

                            // [DONE]のチェック
                            if jsonString == "[DONE]" {
                                continuation.finish()
                                return
                            }

                            // JSONパース
                            if let data = jsonString.data(using: .utf8),
                               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                                // エラーチェック
                                if let error = json["error"] as? [String: Any],
                                   let message = error["message"] as? String {
                                    continuation.finish(throwing: ChatAPIError.serverError(message))
                                    return
                                }

                                // テキストの抽出
                                if let delta = json["delta"] as? [String: Any],
                                   let text = delta["text"] as? String {
                                    continuation.yield(text)
                                }
                            }
                        }
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    private func buildStreamingRequest(
        messages: [ChatMessage],
        mcpContext: MCPContext?,
        apiKey: String
    ) -> URLRequest? {
        guard let url = URL(string: "\(baseURL)/messages") else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        // ヘッダーの設定
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")

        // MCPコンテキストがある場合はベータヘッダーを追加
        if mcpContext != nil {
            request.setValue(mcpBetaVersion, forHTTPHeaderField: "anthropic-beta")
        }

        // ボディの構築（ストリーミング用）
        var body = buildRequestBody(messages: messages, mcpContext: mcpContext)
        body["stream"] = true // ストリーミングを有効化

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            return request
        } catch {
            logger.error("リクエストボディのシリアライズエラー: \(error)")
            return nil
        }
    }
}
