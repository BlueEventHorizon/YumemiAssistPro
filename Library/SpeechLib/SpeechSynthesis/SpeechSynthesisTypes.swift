import Foundation

// MARK: - State Type

/// 音声合成の状態
public enum SpeechSynthesisState: Sendable {
    /// 開始
    case started
    /// 進行中（進捗率）
    case inProgress(Float)
    /// 完了
    case finished
    /// キャンセル
    case cancelled
    /// エラー
    case error(String)
}

// MARK: - Error Type

/// 音声合成のエラー
public enum SpeechSynthesisError: LocalizedError {
    case synthesisUnavailable
    case invalidText
    case audioSessionError(String)

    public var errorDescription: String? {
        switch self {
        case .synthesisUnavailable:
            "音声合成が利用できません"
        case .invalidText:
            "無効なテキストです"
        case let .audioSessionError(message):
            "オーディオセッションエラー: \(message)"
        }
    }
}
