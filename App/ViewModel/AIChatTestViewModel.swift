import Domain
import Foundation
import Library
import Speech
import Tools

/// AI会話テスト用のViewModel
@MainActor
@Observable
public final class AIChatTestViewModel {
    // MARK: - Properties

    /// 音声認識サービス
    private let speechRecognitionService: SpeechRecognitionServiceType

    /// 音声合成サービス
    private let speechSynthesisService: SpeechSynthesisServiceType

    /// Anthropic APIサービス
    private let anthropicAPIService: ChatServiceType

    /// 会話履歴
    public private(set) var chatHistory: [(role: String, message: String)] = []

    /// 現在の状態
    public enum State {
        case idle // 待機中
        case listening // 音声認識中
        case processing // API処理中
        case speaking // 音声合成中
    }

    public private(set) var state: State = .idle

    /// エラーメッセージ
    public private(set) var errorMessage: String?

    /// APIキーの設定状態
    public private(set) var isAPIKeyConfigured = false

    /// 音声認識の権限状態
    public private(set) var speechPermissionStatus = "確認中..."

    // MARK: - Initialization

    public init(
        speechRecognitionService: SpeechRecognitionServiceType,
        speechSynthesisService: SpeechSynthesisServiceType,
        anthropicAPIService: ChatServiceType
    ) {
        self.speechRecognitionService = speechRecognitionService
        self.speechSynthesisService = speechSynthesisService
        self.anthropicAPIService = anthropicAPIService

        Task {
            await checkPermissionsAndAPIKey()
        }
    }

    // MARK: - Public Methods

    /// 音声入力を開始
    public func startListening() {
        Task {
            errorMessage = nil

            // 権限チェック
            let status = await speechRecognitionService.authorizationStatus()
            if status != .authorized {
                errorMessage = "音声認識の権限が許可されていません"
                return
            }

            // APIキーチェック
            if !isAPIKeyConfigured {
                errorMessage = "APIキーが設定されていません"
                return
            }

            do {
                state = .listening

                // 音声認識を開始
                let resultStream = await speechRecognitionService.recognitionResultStream()
                try await speechRecognitionService.startRecognition()

                // 結果を待機
                for await result in resultStream {
                    if result.text.hasPrefix("["), result.text.hasSuffix("]") {
                        // エラーメッセージの処理
                        if result.text.contains("音声が検出されませんでした") {
                            continue // 音声未検出は無視して継続
                        } else {
                            errorMessage = result.text
                            state = .idle
                            break
                        }
                    } else if result.isFinal {
                        // 最終結果を取得したらAPI呼び出し
                        await processUserInput(result.text)
                        break
                    }
                }
            } catch {
                errorMessage = "音声認識エラー: \(error.localizedDescription)"
                state = .idle
            }
        }
    }

    /// 音声入力を停止
    public func stopListening() {
        Task {
            await speechRecognitionService.stopRecognition()
            state = .idle
        }
    }

    /// 会話履歴をクリア
    public func clearHistory() {
        chatHistory.removeAll()
        Task {
            await anthropicAPIService.resetContext()
        }
    }

    /// 権限をリクエスト
    public func requestPermissions() {
        Task {
            let status = await speechRecognitionService.requestAuthorization()
            await updateSpeechPermissionStatus(status)
        }
    }

    /// エラーメッセージを設定
    public func setErrorMessage(_ message: String?) {
        errorMessage = message
    }

    // MARK: - Private Methods

    private func checkPermissionsAndAPIKey() async {
        // 音声認識権限の確認
        let status = await speechRecognitionService.authorizationStatus()
        await updateSpeechPermissionStatus(status)

        // APIキーの確認
        isAPIKeyConfigured = await anthropicAPIService.isAPIKeyConfigured()
    }

    private func updateSpeechPermissionStatus(_ status: SpeechAuthorizationStatus) {
        switch status {
        case .notDetermined:
            speechPermissionStatus = "音声認識の権限が未設定です"
        case .denied:
            speechPermissionStatus = "音声認識の権限が拒否されています"
        case .restricted:
            speechPermissionStatus = "音声認識の権限が制限されています"
        case .authorized:
            speechPermissionStatus = "音声認識の権限が許可されています"
        }
    }

    private func processUserInput(_ text: String) async {
        // 会話履歴に追加
        chatHistory.append((role: "user", message: text))

        // API呼び出し
        state = .processing

        do {
            // コンテキストの準備
            let messages = chatHistory.map { history in
                ChatMessage(
                    role: history.role == "user" ? .user : .assistant,
                    content: history.message
                )
            }

            let context = ChatContext(messages: messages)

            // APIリクエスト
            let response = try await anthropicAPIService.sendMessage(text, context: context)

            // 応答を会話履歴に追加
            chatHistory.append((role: "assistant", message: response.text))

            // 音声合成で読み上げ
            await speakResponse(response.text)

        } catch let error as ChatAPIError {
            errorMessage = error.localizedDescription
            state = .idle
        } catch {
            errorMessage = "予期しないエラー: \(error.localizedDescription)"
            state = .idle
        }
    }

    private func speakResponse(_ text: String) async {
        state = .speaking

        do {
            // 音声合成の状態ストリームを取得
            let stateStream = await speechSynthesisService.synthesisStateStream()

            // 音声合成を開始
            try await speechSynthesisService.speak(text)

            // 状態を監視
            for await synthState in stateStream {
                switch synthState {
                case .finished, .cancelled:
                    state = .idle
                    return
                case let .error(message):
                    errorMessage = "音声合成エラー: \(message)"
                    state = .idle
                    return
                default:
                    continue
                }
            }
        } catch {
            errorMessage = "音声合成エラー: \(error.localizedDescription)"
            state = .idle
        }
    }
}
