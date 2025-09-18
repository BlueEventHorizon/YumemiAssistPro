import Foundation

/// 音声認識プロバイダー
public enum SpeechRecognitionProvider: String, CaseIterable, Sendable {
    case apple = "apple"
    case google = "google" // 将来の拡張用
    case amazon = "amazon" // 将来の拡張用

    /// デフォルトプロバイダー
    public static var `default`: SpeechRecognitionProvider { .apple }

    /// 表示名
    public var displayName: String {
        switch self {
        case .apple:
            "Apple Speech"
        case .google:
            "Google Speech"
        case .amazon:
            "Amazon Transcribe"
        }
    }
}

/// 音声合成プロバイダー
public enum SpeechSynthesisProvider: String, CaseIterable, Sendable {
    case apple = "apple"
    case google = "google" // 将来の拡張用
    case amazon = "amazon" // 将来の拡張用

    /// デフォルトプロバイダー
    public static var `default`: SpeechSynthesisProvider { .apple }

    /// 表示名
    public var displayName: String {
        switch self {
        case .apple:
            "Apple Speech"
        case .google:
            "Google Text-to-Speech"
        case .amazon:
            "Amazon Polly"
        }
    }
}
