import Foundation
import Library
import Tools

/// アプリケーション設定のDataStore
public protocol AppSettingsDataStoreType: ChatConfigType, Sendable {
    // AnthropicAPIConfigType プロパティは継承される:
    // - var apiKey: String { get }
    // - var mcpServerURL: String? { get }
    // - var mcpServerName: String? { get }
    // - var mcpAuthToken: String? { get }
    // - var systemPrompt: String? { get }

    /// 音声合成速度
    var speechRate: Float { get async }

    /// APIキーを更新
    func updateAPIKey(_ apiKey: String?) async throws

    /// MCP設定を更新
    func updateMCPSettings(serverURL: String?, serverName: String?, authToken: String?) async throws

    /// 音声速度を更新
    func updateSpeechRate(_ rate: Float) async throws

    /// システムプロンプトを更新
    func updateSystemPrompt(_ prompt: String) async throws

    /// 設定をクリア
    func clearSettings() async throws

    /// 設定変更の通知ストリーム（各プロパティの変更通知）
    func settingsChangeStream() async -> AsyncStream<String>
}

/// アプリケーション設定のDataStore実装への要求
public protocol AppSettingsDataStoreImplType: AppSettingsDataStoreType {
    /// 設定をセキュアに保存する実装が必要
    /// - Keychainを使用してAPIキーを暗号化保存
    /// - UserDefaultsを使用してその他の設定を保存
}

// MARK: - Error Type

/// アプリケーション設定のエラー
public enum AppSettingsError: LocalizedError {
    case invalidAPIKey(String)
    case saveFailed(String)

    public var errorDescription: String? {
        switch self {
        case let .invalidAPIKey(message):
            "APIキーエラー: \(message)"
        case let .saveFailed(message):
            "保存エラー: \(message)"
        }
    }
}
