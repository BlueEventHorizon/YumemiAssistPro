import Foundation

// MARK: - Authorization Status

/// 音声認識の権限状態（プロバイダー非依存）
@frozen
public enum SpeechAuthorizationStatus: Sendable {
    case notDetermined
    case authorized
    case denied
    case restricted
}

// MARK: - Result Type

/// 音声認識の結果
public struct SpeechRecognitionResult: Sendable {
    /// 認識されたテキスト
    public let text: String

    /// 認識が最終的な結果かどうか
    public let isFinal: Bool

    /// 信頼度（0.0〜1.0）
    public let confidence: Float

    public init(text: String, isFinal: Bool, confidence: Float) {
        self.text = text
        self.isFinal = isFinal
        self.confidence = confidence
    }
}

// MARK: - Error Type

/// 音声認識のエラー
public enum SpeechRecognitionError: LocalizedError {
    case notAuthorized
    case recognizerNotAvailable
    case audioEngineError(String)
    case recognitionTaskError(String)

    public var errorDescription: String? {
        switch self {
        case .notAuthorized:
            "音声認識の権限が許可されていません"
        case .recognizerNotAvailable:
            "音声認識が利用できません"
        case let .audioEngineError(message):
            "オーディオエンジンエラー: \(message)"
        case let .recognitionTaskError(message):
            "認識タスクエラー: \(message)"
        }
    }
}
