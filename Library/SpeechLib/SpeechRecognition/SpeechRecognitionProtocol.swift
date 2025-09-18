import Foundation

/// 音声認識サービスのプロトコル
public protocol SpeechRecognitionServiceType: Sendable {
    /// 音声認識の権限状態を取得
    func authorizationStatus() async -> SpeechAuthorizationStatus

    /// 音声認識の権限をリクエスト
    func requestAuthorization() async -> SpeechAuthorizationStatus

    /// 音声認識を開始
    func startRecognition() async throws

    /// 音声認識を停止
    func stopRecognition() async

    /// 認識結果のストリームを取得
    func recognitionResultStream() async -> AsyncStream<SpeechRecognitionResult>
}
