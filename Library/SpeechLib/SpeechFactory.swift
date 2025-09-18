import Foundation

/// 音声サービスのファクトリー
/// プロバイダーに応じた実装を生成する
public struct SpeechFactory {
    /// 音声認識サービスを生成
    /// - Parameter provider: 音声認識プロバイダー
    /// - Returns: 指定されたプロバイダーの音声認識サービス
    public static func createRecognitionService(provider: SpeechRecognitionProvider) -> SpeechRecognitionServiceType {
        switch provider {
        case .apple:
            SpeechRecognitionService()
        case .google:
            // 将来の実装
            // return GoogleSpeechRecognitionService()
            fatalError("Google Speech Recognition is not yet implemented")
        case .amazon:
            // 将来の実装
            // return AmazonTranscribeService()
            fatalError("Amazon Transcribe is not yet implemented")
        }
    }

    /// 音声合成サービスを生成
    /// - Parameter provider: 音声合成プロバイダー
    /// - Returns: 指定されたプロバイダーの音声合成サービス
    public static func createSynthesisService(provider: SpeechSynthesisProvider) -> SpeechSynthesisServiceType {
        switch provider {
        case .apple:
            SpeechSynthesisService()
        case .google:
            // 将来の実装
            // return GoogleTextToSpeechService()
            fatalError("Google Text-to-Speech is not yet implemented")
        case .amazon:
            // 将来の実装
            // return AmazonPollyService()
            fatalError("Amazon Polly is not yet implemented")
        }
    }
}
