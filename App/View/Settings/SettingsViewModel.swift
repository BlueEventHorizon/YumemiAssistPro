import Domain
import Foundation
import Library
import Tools

/// 設定画面のViewModel
@MainActor
@Observable
final class SettingsViewModel {
    // 入力フィールド
    var apiKeyInput = ""
    var mcpServerURLInput = ""
    var mcpServerNameInput = ""
    var mcpAuthTokenInput = ""
    var speechRateInput: Float = SpeechConstants.defaultSpeechRate

    // 現在の設定値（直接DataStoreから取得）
    var currentAPIKey = ""
    var currentMCPServerURL: String?
    private var currentMCPServerName: String?
    private var currentMCPAuthToken: String?
    private var currentSpeechRate: Float = SpeechConstants.defaultSpeechRate

    // マスクされたAPIキー
    var maskedAPIKey: String {
        guard !currentAPIKey.isEmpty else { return "未設定" }
        let key = currentAPIKey
        if key.count > 8 {
            let prefix = String(key.prefix(4))
            let suffix = String(key.suffix(4))
            return "\(prefix)...\(suffix)"
        } else {
            return key
        }
    }

    // UI状態
    var isSaving = false
    var showError = false
    var errorMessage = ""
    var showClearConfirmation = false
    var showSaveSuccess = false

    // DataStore
    private let appSettingsDataStore: AppSettingsDataStoreType

    // 変更があるかどうか
    var hasChanges: Bool {
        let hasAPIKeyChange = !apiKeyInput.isEmpty && apiKeyInput != currentAPIKey
        let hasServerURLChange = mcpServerURLInput != (currentMCPServerURL ?? "")
        let hasServerNameChange = mcpServerNameInput != (currentMCPServerName ?? "")
        let hasAuthTokenChange = mcpAuthTokenInput != (currentMCPAuthToken ?? "")
        let hasSpeechRateChange = abs(speechRateInput - currentSpeechRate) > 0.01

        return hasAPIKeyChange || hasServerURLChange || hasServerNameChange || hasAuthTokenChange || hasSpeechRateChange
    }

    init(appSettingsDataStore: AppSettingsDataStoreType?) {
        // nilの場合はMockを使用
        self.appSettingsDataStore = appSettingsDataStore ?? AppSettingsDataStoreMock()
    }

    /// 設定を読み込み
    func loadSettings() async {
        // DataStoreから現在の設定を直接取得
        currentAPIKey = await appSettingsDataStore.apiKey
        currentMCPServerURL = await appSettingsDataStore.mcpServerURL
        currentMCPServerName = await appSettingsDataStore.mcpServerName
        currentMCPAuthToken = await appSettingsDataStore.mcpAuthToken
        currentSpeechRate = await appSettingsDataStore.speechRate

        // 現在の設定を表示（APIキーは表示しない）
        apiKeyInput = ""
        mcpServerURLInput = currentMCPServerURL ?? ""
        mcpServerNameInput = currentMCPServerName ?? ""
        mcpAuthTokenInput = currentMCPAuthToken ?? ""
        speechRateInput = currentSpeechRate
    }

    /// 設定を保存
    func saveSettings() async {
        isSaving = true
        defer { isSaving = false }

        do {
            // DataStoreの各メソッドを使用して個別に更新
            if !apiKeyInput.isEmpty {
                try await appSettingsDataStore.updateAPIKey(apiKeyInput)
            }

            try await appSettingsDataStore.updateMCPSettings(
                serverURL: mcpServerURLInput.isEmpty ? nil : mcpServerURLInput,
                serverName: mcpServerNameInput.isEmpty ? nil : mcpServerNameInput,
                authToken: mcpAuthTokenInput.isEmpty ? nil : mcpAuthTokenInput
            )

            try await appSettingsDataStore.updateSpeechRate(speechRateInput)

            // 成功
            showSaveSuccess = true

            // 設定を再読み込み
            await loadSettings()

        } catch {
            showError(error.localizedDescription)
        }
    }

    /// 設定をクリア
    func clearSettings() async {
        do {
            try await appSettingsDataStore.clearSettings()

            // フィールドをクリア
            apiKeyInput = ""
            mcpServerURLInput = ""
            mcpServerNameInput = ""
            mcpAuthTokenInput = ""
            speechRateInput = SpeechConstants.defaultSpeechRate

            // 設定を再読み込み
            await loadSettings()

        } catch {
            showError(error.localizedDescription)
        }
    }

    /// エラーを表示
    private func showError(_ message: String) {
        errorMessage = message
        showError = true
        logger.error("SettingsViewModel error: \(message)")
    }
}

// MARK: - Mock

private actor AppSettingsDataStoreMock: AppSettingsDataStoreType {
    private var _anthropicAPIKey: String = ""
    private var _mcpServerURL: String?
    private var _mcpServerName: String?
    private var _mcpAuthToken: String?
    private var _speechRate: Float = SpeechConstants.defaultSpeechRate

    // AppSettingsDataStoreType プロパティ
    var speechRate: Float {
        get async { _speechRate }
    }

    // AnthropicAPIConfigType プロパティ
    var apiKey: String {
        get async { _anthropicAPIKey }
    }

    var mcpServerURL: String? {
        get async { _mcpServerURL }
    }

    var mcpServerName: String? {
        get async { _mcpServerName }
    }

    var mcpAuthToken: String? {
        get async { _mcpAuthToken }
    }

    var systemPrompt: String? {
        get async { nil }
    }

    func updateAPIKey(_ apiKey: String?) async throws {
        _anthropicAPIKey = apiKey ?? ""
    }

    func updateMCPSettings(serverURL: String?, serverName: String?, authToken: String?) async throws {
        _mcpServerURL = serverURL
        _mcpServerName = serverName
        _mcpAuthToken = authToken
    }

    func updateSpeechRate(_ rate: Float) async throws {
        _speechRate = rate
    }

    func updateSystemPrompt(_ prompt: String) async throws {
        // Mock実装では何もしない
    }

    func clearSettings() async throws {
        _anthropicAPIKey = ""
        _mcpServerURL = nil
        _mcpServerName = nil
        _mcpAuthToken = nil
        _speechRate = SpeechConstants.defaultSpeechRate
    }

    func settingsChangeStream() async -> AsyncStream<String> {
        AsyncStream { continuation in
            continuation.yield("mock_change")
        }
    }
}
