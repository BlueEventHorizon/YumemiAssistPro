import Foundation

/// 音声合成関連の定数
public enum SpeechConstants {
    /// 音声合成速度のデフォルト値
    public static let defaultSpeechRate: Float = 0.5

    /// 音声合成速度の最小値
    public static let minSpeechRate: Float = 0.1

    /// 音声合成速度の最大値
    public static let maxSpeechRate: Float = 2.0

    /// 音声合成速度のステップ値
    public static let speechRateStep: Float = 0.1

    /// 音声合成のピッチ倍率
    public static let defaultPitchMultiplier: Float = 1.1

    /// 音声合成の音量
    public static let defaultVolume: Float = 0.9
}
