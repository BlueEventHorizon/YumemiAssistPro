import Foundation

/// Chatサービスの設定情報プロトコル
public protocol ChatConfigType: Sendable {
    /// Anthropic APIキー
    var apiKey: String { get async }

    /// MCPサーバーのURL（オプション）
    var mcpServerURL: String? { get async }

    /// MCPサーバー名（オプション）
    var mcpServerName: String? { get async }

    /// MCP認証トークン（オプション）
    var mcpAuthToken: String? { get async }

    /// システムプロンプト（オプション）
    var systemPrompt: String? { get async }
}
