import Foundation

// MARK: - Anthropic API用のRole文字列変換
extension ChatMessage.Role {
    /// Anthropic APIで使用される文字列
    var anthropicAPIString: String {
        switch self {
        case .user:
            "user"
        case .assistant:
            "assistant"
        }
    }
}
