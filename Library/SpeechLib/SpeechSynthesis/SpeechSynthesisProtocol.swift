import Foundation

/// 音声合成サービスのプロトコル
public protocol SpeechSynthesisServiceType: Sendable {
    /// テキストを音声に変換して再生
    func speak(_ text: String) async throws

    /// 速度を指定してテキストを音声に変換して再生
    func speak(_ text: String, rate: Float) async throws

    /// 音声合成を停止
    func stopSpeaking() async

    /// 音声合成中かどうか
    func isSpeaking() async -> Bool

    /// 音声合成の状態ストリームを取得
    func synthesisStateStream() async -> AsyncStream<SpeechSynthesisState>
}
