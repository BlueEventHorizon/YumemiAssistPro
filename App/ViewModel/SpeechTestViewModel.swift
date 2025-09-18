import Domain
import Foundation
import Library
import Speech
import Tools

/// 音声機能テスト用のViewModel
@MainActor
@Observable
public final class SpeechTestViewModel {
    // MARK: - Properties

    /// 音声認識サービス
    private let speechRecognitionService: SpeechRecognitionServiceType

    /// 音声合成サービス
    private let speechSynthesisService: SpeechSynthesisServiceType

    /// 認識されたテキスト
    public private(set) var recognizedText = ""

    /// 音声認識中かどうか
    public private(set) var isRecognizing = false

    /// 音声合成中かどうか
    public private(set) var isSpeaking = false

    /// エラーメッセージ
    public private(set) var errorMessage: String?

    /// 権限状態のメッセージ
    public private(set) var permissionStatus = "権限状態を確認中..."

    // MARK: - Initialization

    public init(
        speechRecognitionService: SpeechRecognitionServiceType,
        speechSynthesisService: SpeechSynthesisServiceType
    ) {
        self.speechRecognitionService = speechRecognitionService
        self.speechSynthesisService = speechSynthesisService

        Task {
            await checkPermissions()
        }
    }

    // MARK: - Public Methods

    /// 権限をリクエスト
    public func requestPermissions() {
        Task {
            errorMessage = nil

            let status = await speechRecognitionService.requestAuthorization()
            await updatePermissionStatus(status)

            if status != .authorized {
                errorMessage = "音声認識の権限が許可されていません"
            }
        }
    }

    /// 音声認識を開始
    public func startRecognition() {
        Task {
            errorMessage = nil

            // 権限チェック
            let status = await speechRecognitionService.authorizationStatus()
            if status != .authorized {
                errorMessage = "音声認識の権限が許可されていません"
                return
            }

            do {
                isRecognizing = true
                recognizedText = "音声認識を開始しました..."

                // 認識結果のストリームを取得
                let resultStream = await speechRecognitionService.recognitionResultStream()

                // 音声認識を開始
                try await speechRecognitionService.startRecognition()

                // 結果を受信
                for await result in resultStream {
                    if result.text.hasPrefix("["), result.text.hasSuffix("]") {
                        // エラーまたは情報メッセージ
                        if result.text.contains("音声が検出されませんでした") {
                            // 音声未検出の場合は、メッセージを表示するが認識は継続
                            errorMessage = "音声が検出されませんでした。話しかけてください..."
                        } else {
                            // その他のエラーメッセージ
                            errorMessage = result.text
                            if result.isFinal {
                                isRecognizing = false
                                break
                            }
                        }
                    } else {
                        // 正常な認識結果
                        recognizedText = result.text
                        errorMessage = nil // エラーメッセージをクリア
                        if result.isFinal {
                            isRecognizing = false
                            break
                        }
                    }
                }
            } catch {
                errorMessage = "音声認識エラー: \(error.localizedDescription)"
                isRecognizing = false
            }
        }
    }

    /// 音声認識を停止
    public func stopRecognition() {
        Task {
            await speechRecognitionService.stopRecognition()
            isRecognizing = false
        }
    }

    /// テキストを音声で読み上げ
    public func speak(_ text: String) {
        Task {
            errorMessage = nil

            if text.isEmpty {
                errorMessage = "読み上げるテキストを入力してください"
                return
            }

            do {
                isSpeaking = true

                // 音声合成の状態ストリームを取得
                let stateStream = await speechSynthesisService.synthesisStateStream()

                // 音声合成を開始
                try await speechSynthesisService.speak(text)

                // 状態を監視
                for await state in stateStream {
                    switch state {
                    case .finished, .cancelled:
                        isSpeaking = false
                    case let .error(message):
                        errorMessage = "音声合成エラー: \(message)"
                        isSpeaking = false
                    default:
                        continue
                    }
                }
            } catch {
                errorMessage = "音声合成エラー: \(error.localizedDescription)"
                isSpeaking = false
            }
        }
    }

    /// 音声合成を停止
    public func stopSpeaking() {
        Task {
            await speechSynthesisService.stopSpeaking()
            isSpeaking = false
        }
    }

    /// サンプルテキストを読み上げ
    public func speakSampleText() {
        speak("こんにちは。音声合成のテストです。正常に動作しています。")
    }

    // MARK: - Private Methods

    private func checkPermissions() async {
        let status = await speechRecognitionService.authorizationStatus()
        await updatePermissionStatus(status)
    }

    private func updatePermissionStatus(_ status: SpeechAuthorizationStatus) {
        switch status {
        case .notDetermined:
            permissionStatus = "音声認識の権限が未設定です"
        case .denied:
            permissionStatus = "音声認識の権限が拒否されています"
        case .restricted:
            permissionStatus = "音声認識の権限が制限されています"
        case .authorized:
            permissionStatus = "音声認識の権限が許可されています"
        }
    }
}
