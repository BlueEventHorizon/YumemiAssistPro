import Foundation

/// チャットサービスのプロバイダー
public enum ChatProvider: String, CaseIterable, Sendable {
    case anthropic = "anthropic"
    case openai = "openai" // 将来の拡張用
    case gemini = "gemini" // 将来の拡張用

    /// デフォルトプロバイダー
    public static var `default`: ChatProvider { .anthropic }

    /// 表示名
    public var displayName: String {
        switch self {
        case .anthropic:
            "Anthropic Claude"
        case .openai:
            "OpenAI GPT"
        case .gemini:
            "Google Gemini"
        }
    }
}
