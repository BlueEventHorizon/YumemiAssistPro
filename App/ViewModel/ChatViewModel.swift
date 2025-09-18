import Domain
import Foundation
import Library
import SwiftUI
import Tools

/// AI会話画面のViewModel
@MainActor
@Observable
final class ChatViewModel {
    // UI表示用のプロパティ
    var messages: [ChatMessage] = []
    var inputText: String = ""
    var isRecording: Bool = false
    var voiceAnimationState: VoiceAnimationState = .idle
    var showError: Bool = false
    var errorMessage: String = ""
    var showPermissionAlert: Bool = false

    // MCP設定状況を追跡
    var isMCPConfigured: Bool = false
    var mcpUsageInfo: String = "MCP未設定"
    var lastMCPActivity: String = ""

    // Services
    private let speechRecognitionService: SpeechRecognitionServiceType
    private let speechSynthesisService: SpeechSynthesisServiceType
    private let anthropicAPIService: ChatServiceType
    private let appSettingsDataStore: AppSettingsDataStoreType

    // 音声認識の結果を保持
    private var currentTranscription: String = ""
    private var recognitionTask: Task<Void, Never>?
    private var synthesisTask: Task<Void, Never>?

    // 音声合成用の差分テキスト管理
    private var lastSpokenTextLength: Int = 0
    private var isSpeakingStreamResponse: Bool = false

    init(
        speechRecognitionService: SpeechRecognitionServiceType,
        speechSynthesisService: SpeechSynthesisServiceType,
        anthropicAPIService: ChatServiceType,
        appSettingsDataStore: AppSettingsDataStoreType
    ) {
        self.speechRecognitionService = speechRecognitionService
        self.speechSynthesisService = speechSynthesisService
        self.anthropicAPIService = anthropicAPIService
        self.appSettingsDataStore = appSettingsDataStore
    }

    func onAppear() async {
        // 音声認識の権限確認
        await checkSpeechRecognitionPermission()

        // MCP設定状態の監視
        await startMonitoringMCPSettings()
    }

    /// APIキーが設定されているか確認
    func isAPIKeyConfigured() async -> Bool {
        await anthropicAPIService.isAPIKeyConfigured()
    }

    /// 音声認識の権限を確認
    private func checkSpeechRecognitionPermission() async {
        let status = await speechRecognitionService.authorizationStatus()

        switch status {
        case .notDetermined:
            let newStatus = await speechRecognitionService.requestAuthorization()
            if newStatus != .authorized {
                showPermissionAlert = true
            }
        case .denied, .restricted:
            showPermissionAlert = true
        case .authorized:
            break
        @unknown default:
            break
        }
    }

    /// MCP設定状態の監視を開始
    private func startMonitoringMCPSettings() async {
        Task {
            let stream = await appSettingsDataStore.settingsChangeStream()
            for await _ in stream {
                await updateMCPUsageInfo()
            }
        }

        // 初期設定を確認
        await updateMCPUsageInfo()
    }

    /// MCP使用状況の情報を更新
    private func updateMCPUsageInfo() async {
        let mcpServerURL = await appSettingsDataStore.mcpServerURL
        let hasValidMCPConfig = mcpServerURL?.isEmpty == false

        if hasValidMCPConfig {
            isMCPConfigured = true
            mcpUsageInfo = "MCP設定済み"
            if !lastMCPActivity.isEmpty {
                // 既存のアクティビティ情報を保持
            } else {
                lastMCPActivity = "設定: \(Date().formatted(date: .omitted, time: .shortened))"
            }
        } else {
            isMCPConfigured = false
            mcpUsageInfo = "MCP未設定"
            lastMCPActivity = ""
        }
    }

    /// 音声入力のオン/オフを切り替え
    func toggleVoiceInput() async {
        if isRecording {
            await stopVoiceInput()
        } else {
            await startVoiceInput()
        }
    }

    /// 音声入力を開始
    func startVoiceInput() async {
        // 権限確認
        let status = await speechRecognitionService.authorizationStatus()
        guard status == .authorized else {
            showPermissionAlert = true
            return
        }

        // 音声合成を停止（AI側のTTSを止める）
        await speechSynthesisService.stopSpeaking()
        synthesisTask?.cancel()
        synthesisTask = nil

        isRecording = true
        voiceAnimationState = .listening
        currentTranscription = ""

        // 音声認識を開始
        do {
            try await speechRecognitionService.startRecognition()

            // 認識結果のストリームを監視
            recognitionTask = Task {
                let stream = await speechRecognitionService.recognitionResultStream()
                for await result in stream {
                    currentTranscription = result.text
                }
            }
        } catch {
            showError("音声認識の開始に失敗しました: \(error.localizedDescription)")
            isRecording = false
            voiceAnimationState = .idle
        }
    }

    /// 音声入力を停止
    func stopVoiceInput() async {
        isRecording = false

        // 音声認識を停止
        await speechRecognitionService.stopRecognition()
        recognitionTask?.cancel()
        recognitionTask = nil

        // 認識結果がある場合は処理
        if !currentTranscription.isEmpty {
            await processUserInput(currentTranscription)
        } else {
            voiceAnimationState = .idle
        }
    }

    /// テキストメッセージを送信（デバッグ用）
    func sendTextMessage() async {
        guard !inputText.isEmpty else { return }

        let text = inputText
        inputText = ""

        await processUserInput(text)
    }

    /// ユーザー入力を処理
    private func processUserInput(_ text: String) async {
        // ユーザーメッセージを追加
        let userMessage = ChatMessage(
            role: .user,
            content: text,
            timestamp: Date()
        )
        messages.append(userMessage)

        // 処理中状態に更新
        voiceAnimationState = .processing

        // AIに送信
        do {
            // 会話コンテキストを準備（MCPコンテキストはAnthropicAPIServiceで作成される）
            let context = ChatContext(
                messages: messages,
                mcpContext: nil // AnthropicAPIServiceでMCP設定から自動生成される
            )

            // ストリーミングレスポンスを取得
            let stream = try await anthropicAPIService.streamMessage(text, context: context)

            // MCP使用状況を更新
            if isMCPConfigured {
                lastMCPActivity = "MCP使用: \(Date().formatted(date: .omitted, time: .shortened))"
                logger.info("MCP設定済み状態でメッセージを送信しました（ストリーミング）")
            }

            // AIレスポンス用のメッセージを作成（初期は空）
            let assistantMessage = ChatMessage(
                role: .assistant,
                content: "",
                timestamp: Date()
            )
            messages.append(assistantMessage)
            let messageIndex = messages.count - 1

            // ストリーミングレスポンスを処理
            var accumulatedText = ""
            lastSpokenTextLength = 0
            isSpeakingStreamResponse = true

            for try await chunk in stream {
                accumulatedText += chunk

                // UIを更新
                messages[messageIndex] = ChatMessage(
                    role: .assistant,
                    content: accumulatedText,
                    timestamp: assistantMessage.timestamp
                )

                // 差分テキストを音声合成
                if accumulatedText.count > lastSpokenTextLength {
                    let startIndex = accumulatedText.index(accumulatedText.startIndex, offsetBy: lastSpokenTextLength)
                    let newText = String(accumulatedText[startIndex...])

                    // 意味のあるテキストチャンクが追加されたら読み上げ
                    if shouldSpeakText(newText) {
                        await speakDeltaText(newText)
                        lastSpokenTextLength = accumulatedText.count
                    }
                }
            }

            // ストリーミング完了
            isSpeakingStreamResponse = false

            // 最後の差分を確実に読み上げ
            if accumulatedText.count > lastSpokenTextLength {
                let startIndex = accumulatedText.index(accumulatedText.startIndex, offsetBy: lastSpokenTextLength)
                let remainingText = String(accumulatedText[startIndex...])
                if !remainingText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    await speakDeltaText(remainingText)
                }
            }

            // 全ての音声合成が完了するまで待機
            await waitForSpeechCompletion()

        } catch {
            showError("エラーが発生しました: \(error.localizedDescription)")
            voiceAnimationState = .idle
        }
    }

    /// 音声で返答
    private func speakResponse(_ text: String) async {
        voiceAnimationState = .speaking

        // 既存の音声合成を停止
        await speechSynthesisService.stopSpeaking()

        // 設定から音声速度を取得
        let speechRate = await appSettingsDataStore.speechRate

        // 新しい音声合成を開始
        do {
            try await speechSynthesisService.speak(text, rate: speechRate)

            // 音声合成の状態を監視
            synthesisTask = Task {
                let stream = await speechSynthesisService.synthesisStateStream()
                for await state in stream {
                    if case .finished = state {
                        voiceAnimationState = .idle
                        break
                    }
                }
            }
        } catch {
            showError("音声合成エラー: \(error.localizedDescription)")
            voiceAnimationState = .idle
        }
    }

    /// エラーを表示
    private func showError(_ message: String) {
        errorMessage = message
        showError = true
        logger.error("ChatViewModel error: \(message)")
    }

    /// 差分テキストの音声合成
    private func speakDeltaText(_ text: String) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        voiceAnimationState = .speaking

        // 設定から音声速度を取得
        let speechRate = await appSettingsDataStore.speechRate

        do {
            // 音声合成サービスに追加（キューイングされる）
            try await speechSynthesisService.speak(text, rate: speechRate)
        } catch {
            logger.error("差分音声合成エラー: \(error.localizedDescription)")
        }
    }

    /// テキストが音声合成に適しているか判定
    private func shouldSpeakText(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // 空白のみ、または短すぎるテキストは読み上げない
        if trimmed.isEmpty || trimmed.count < 5 {
            return false
        }

        // 句読点で終わる、または一定の長さに達したら読み上げ
        let endsWithPunctuation = trimmed.hasSuffix("。") ||
            trimmed.hasSuffix("！") ||
            trimmed.hasSuffix("？") ||
            trimmed.hasSuffix(".") ||
            trimmed.hasSuffix("!") ||
            trimmed.hasSuffix("?")

        return endsWithPunctuation || trimmed.count > 30
    }

    /// 音声合成の完了を待機
    private func waitForSpeechCompletion() async {
        // 音声合成が完了するまで待機
        while await speechSynthesisService.isSpeaking() {
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1秒
        }
        voiceAnimationState = .idle
    }
}

// MARK: - ChatMessage Extension

extension ChatMessage: Identifiable {
    public var id: String {
        "\(role)_\(timestamp.timeIntervalSince1970)"
    }
}
