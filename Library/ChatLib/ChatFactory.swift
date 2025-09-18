import Foundation

/// AIチャットサービスのファクトリー
/// プロバイダーに応じた実装を生成する
public struct ChatFactory {
    /// チャットサービスを生成
    /// - Parameters:
    ///   - provider: チャットプロバイダー
    ///   - config: チャット設定
    /// - Returns: 指定されたプロバイダーのチャットサービス
    public static func createChatService(provider: ChatProvider, config: ChatConfigType) -> ChatServiceType {
        // プロバイダーに応じたAPIClientを生成してインジェクト
        let apiClient: ChatAPIClientType
        switch provider {
        case .anthropic:
            apiClient = AnthropicAPIClient()
        case .openai:
            // 将来の実装
            // apiClient = OpenAIAPIClient()
            fatalError("OpenAI client is not yet implemented")
        case .gemini:
            // 将来の実装
            // apiClient = GeminiAPIClient()
            fatalError("Gemini client is not yet implemented")
        }

        // ChatServiceにAPIClientをインジェクト
        return ChatService(config: config, apiClient: apiClient)
    }
}
