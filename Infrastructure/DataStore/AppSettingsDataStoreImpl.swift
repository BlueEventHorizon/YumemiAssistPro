import Domain
import Foundation
import Library
import Security
import Tools

/// アプリケーション設定のDataStore実装
public actor AppSettingsDataStoreImpl: AppSettingsDataStoreType {
    // 設定変更通知用のContinuation
    private var settingsChangeContinuation: AsyncStream<String>.Continuation?

    // MARK: - UserDefaults

    private enum UserDefaultsKey: String {
        case mcpServerURL = "mcp.serverURL"
        case mcpServerName = "mcp.serverName"
        case speechRate = "speechRate"
        case systemPrompt = "systemPrompt"
    }

    private static func accessKey(_ key: UserDefaultsKey) -> String {
        "app.settings.\(key.rawValue)"
    }

    @UserDefaultsWrapperOptional(accessKey(.mcpServerURL))
    public var mcpServerURL: String?

    @UserDefaultsWrapperOptional(accessKey(.mcpServerName))
    public var mcpServerName: String?

    @UserDefaultsWrapper(accessKey(.speechRate), defaultValue: SpeechConstants.defaultSpeechRate)
    public var speechRate: Float

    @UserDefaultsWrapperOptional(accessKey(.systemPrompt), defaultValue: "あなたは、株式会社ゆめみの様々なことを説明するアシスタントです。日本語で応答してください。")
    public var systemPrompt: String?

    // MARK: -

    // Keychainのキー
    private enum KeychainKey {
        static let anthropicAPIKey = "app.settings.anthropic.apiKey"
        static let mcpAuthToken = "app.settings.mcp.authToken"
        static let service = "YumemiAssistPro"
    }

    public init() {
        logger.trace("\(#function)")
    }

    // MARK: - Property Accessors

    public var anthropicAPIKey: String? {
        get async {
            getFromKeychain(key: KeychainKey.anthropicAPIKey)
        }
    }

    public var mcpAuthToken: String? {
        get async {
            getFromKeychain(key: KeychainKey.mcpAuthToken)
        }
    }

    // MARK: - AnthropicAPIConfigType適合

    /// AnthropicAPIConfigType用のapiKey（非オプション、非同期）
    public var apiKey: String {
        get async {
            getFromKeychain(key: KeychainKey.anthropicAPIKey) ?? ""
        }
    }

    // MARK: - Update Methods

    public func updateAPIKey(_ apiKey: String?) async throws {
        if let apiKey {
            try saveToKeychain(value: apiKey, key: KeychainKey.anthropicAPIKey)
        } else {
            try deleteFromKeychain(key: KeychainKey.anthropicAPIKey)
        }

        logger.info("APIキーを更新しました")
        settingsChangeContinuation?.yield("anthropicAPIKey")
    }

    public func updateMCPSettings(serverURL: String?, serverName: String?, authToken: String?) async throws {
        // MCPサーバーURLとサーバー名をUserDefaultsに保存
        self.mcpServerURL = serverURL
        self.mcpServerName = serverName

        // MCP認証トークンをKeychainに保存/削除
        if let authToken {
            try saveToKeychain(value: authToken, key: KeychainKey.mcpAuthToken)
        } else {
            try deleteFromKeychain(key: KeychainKey.mcpAuthToken)
        }

        logger.info("MCP設定を更新しました")
        settingsChangeContinuation?.yield("mcpSettings")
    }

    public func updateSpeechRate(_ rate: Float) async throws {
        let clampedRate = max(SpeechConstants.minSpeechRate, min(SpeechConstants.maxSpeechRate, rate))
        self.speechRate = clampedRate

        logger.info("音声速度を更新しました: \(clampedRate)")
        settingsChangeContinuation?.yield("speechRate")
    }

    public func updateSystemPrompt(_ prompt: String) async throws {
        self.systemPrompt = prompt

        logger.info("システムプロンプトを更新しました")
        settingsChangeContinuation?.yield("systemPrompt")
    }

    public func clearSettings() async throws {
        // Keychainからクリア
        try deleteFromKeychain(key: KeychainKey.anthropicAPIKey)
        try deleteFromKeychain(key: KeychainKey.mcpAuthToken)

        // UserDefaultsWrapperで直接クリア
        self.mcpServerURL = nil
        self.mcpServerName = nil
        self.speechRate = SpeechConstants.defaultSpeechRate
        self.systemPrompt = nil // デフォルト値に戻る

        logger.info("設定をクリアしました")
        settingsChangeContinuation?.yield("cleared")
    }

    // MARK: - Keychain操作

    /// Keychainから値を取得
    private func getFromKeychain(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: KeychainKey.service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)

        guard status == errSecSuccess,
              let data = dataTypeRef as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }

        return value
    }

    /// Keychainに値を保存
    private func saveToKeychain(value: String, key: String) throws {
        guard let data = value.data(using: .utf8) else {
            throw AppSettingsError.saveFailed("値のエンコードに失敗しました")
        }

        // 既存のアイテムを削除
        _ = try? deleteFromKeychain(key: key)

        // 新しいアイテムを追加
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: KeychainKey.service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw AppSettingsError.saveFailed("Keychainへの保存に失敗しました: \(status)")
        }
    }

    /// Keychainから値を削除
    private func deleteFromKeychain(key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: KeychainKey.service,
            kSecAttrAccount as String: key
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AppSettingsError.saveFailed("Keychainからの削除に失敗しました: \(status)")
        }
    }

    // MARK: - 設定変更通知

    public func settingsChangeStream() async -> AsyncStream<String> {
        AsyncStream { continuation in
            self.settingsChangeContinuation = continuation

            // UserDefaultsWrapperにより設定は常に利用可能
            continuation.yield("initialized")
        }
    }
}
