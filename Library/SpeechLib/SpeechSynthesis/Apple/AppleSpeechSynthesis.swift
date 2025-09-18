@preconcurrency import AVFoundation
import Foundation
import Tools

// MARK: - Service Implementation

/// 音声合成サービスの実装
public actor SpeechSynthesisService: SpeechSynthesisServiceType {
    /// MainActorで動作する内部実装
    private var synthesisImpl: SpeechSynthesisImpl?

    /// 状態の継続
    private var stateContinuation: AsyncStream<SpeechSynthesisState>.Continuation?

    /// 音声合成キュー管理
    private var speechQueue: [String] = []
    private var isProcessingQueue = false

    public init() {
        logger.trace("\(#function)")
    }

    /// 内部実装の初期化（遅延初期化）
    private func ensureSynthesisImpl() async -> SpeechSynthesisImpl {
        if let impl = synthesisImpl {
            return impl
        }

        let impl = await MainActor.run {
            SpeechSynthesisImpl()
        }
        synthesisImpl = impl
        return impl
    }

    public func speak(_ text: String) async throws {
        // デフォルトレートで音声合成
        try await speak(text, rate: SpeechConstants.defaultSpeechRate)
    }

    public func speak(_ text: String, rate: Float) async throws {
        // テキストの検証
        guard !text.isEmpty else {
            throw SpeechSynthesisError.invalidText
        }

        // 割り込み防止: 既存の音声が再生中の場合は停止しない
        // await stopSpeaking() を削除

        // オーディオセッションの設定
        let audioSession = AVAudioSession.sharedInstance()
        do {
            // 既存のセッションが有効な場合は一度非アクティブ化
            if audioSession.isOtherAudioPlaying {
                try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            }

            // 音声合成用の設定（互換性を考慮してallowBluetoothA2DPを削除）
            do {
                try audioSession.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers, .allowBluetooth])
            } catch {
                // フォールバック: spokenAudioモードが使えない場合はdefaultモードを使用
                logger.warning("spokenAudioモード設定失敗、defaultモードにフォールバック: \(error)")
                try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers, .allowBluetooth])
            }

            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            logger.debug("AVAudioSession設定成功: playback/\(audioSession.mode.rawValue)")
        } catch let error as NSError {
            // より詳細なエラー情報をログに記録
            logger.error("AVAudioSession設定エラー: \(error.localizedDescription), Code: \(error.code), Domain: \(error.domain)")

            // エラーコード-50（paramErr）の場合は、より単純な設定で再試行
            if error.code == -50 {
                do {
                    logger.info("シンプルな設定で再試行中...")
                    try audioSession.setCategory(.playback)
                    try audioSession.setActive(true)
                    logger.debug("AVAudioSession設定成功（シンプル設定）")
                } catch {
                    logger.error("AVAudioSession設定失敗（再試行後）: \(error)")
                    throw SpeechSynthesisError.audioSessionError(error.localizedDescription)
                }
            } else {
                throw SpeechSynthesisError.audioSessionError(error.localizedDescription)
            }
        }

        // 現在音声が再生中の場合はキューに追加
        if await isSpeaking() {
            speechQueue.append(text)
            logger.info("音声合成をキューに追加: \(text)")
            return
        }

        // MainActorで音声合成を実行
        let impl = await ensureSynthesisImpl()
        await MainActor.run {
            impl.speak(text, rate: rate) { [weak self] state in
                Task {
                    await self?.handleStateChange(state)
                }
            }
        }

        // 開始状態を通知
        stateContinuation?.yield(.started)

        logger.info("音声合成を開始: \(text)")
    }

    public func stopSpeaking() async {
        guard let impl = synthesisImpl else { return }

        await MainActor.run {
            impl.stopSpeaking()
        }

        // キューをクリア
        speechQueue.removeAll()
        isProcessingQueue = false

        // キャンセル状態を通知
        if await isSpeaking() {
            stateContinuation?.yield(.cancelled)
        }

        // オーディオセッションの非アクティブ化（改善されたメソッドを使用）
        await deactivateAudioSession()

        logger.info("音声合成を停止")
    }

    public func isSpeaking() async -> Bool {
        guard let impl = synthesisImpl else { return false }

        return await MainActor.run {
            impl.isSpeaking()
        }
    }

    public func synthesisStateStream() async -> AsyncStream<SpeechSynthesisState> {
        AsyncStream { continuation in
            self.stateContinuation = continuation
        }
    }

    // MARK: - Private Methods

    private func handleStateChange(_ state: SpeechSynthesisState) async {
        stateContinuation?.yield(state)

        // 状態に応じたログ出力
        switch state {
        case .started:
            logger.debug("音声合成: 開始")
        case let .inProgress(progress):
            // logger.trace("音声合成: 進行中 \(progress * 100)%")
            break
        case .finished:
            logger.debug("音声合成: 完了")
            // キューに次のテキストがあれば処理
            await processNextInQueue()
            // キューが空の場合のみセッションを非アクティブ化
            if speechQueue.isEmpty {
                await deactivateAudioSession()
            }
        case .cancelled:
            logger.debug("音声合成: キャンセル")
            // オーディオセッションを非アクティブ化
            await deactivateAudioSession()
        case let .error(message):
            logger.error("音声合成エラー: \(message)")
            // エラー時もセッションを非アクティブ化
            await deactivateAudioSession()
        }
    }

    /// キューの次のテキストを処理
    private func processNextInQueue() async {
        guard !speechQueue.isEmpty else {
            isProcessingQueue = false
            return
        }

        let nextText = speechQueue.removeFirst()

        // 設定から音声速度を取得（デフォルト値を使用）
        let rate = SpeechConstants.defaultSpeechRate

        // MainActorで音声合成を実行
        let impl = await ensureSynthesisImpl()
        await MainActor.run {
            impl.speak(nextText, rate: rate) { [weak self] state in
                Task {
                    await self?.handleStateChange(state)
                }
            }
        }

        // 開始状態を通知
        stateContinuation?.yield(.started)

        logger.info("キューから音声合成を開始: \(nextText)")
    }

    /// AVAudioSessionを安全に非アクティブ化
    private func deactivateAudioSession() async {
        let audioSession = AVAudioSession.sharedInstance()

        // 音声合成がまだ進行中の場合は非アクティブ化しない
        if await isSpeaking() {
            logger.debug("音声合成中のため、AVAudioSession非アクティブ化をスキップ")
            return
        }

        do {
            // 少し待機してから非アクティブ化（他のオーディオ処理が完了するのを待つ）
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1秒

            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            logger.debug("AVAudioSession非アクティブ化成功")
        } catch let error as NSError {
            // エラーコード560557684 (0x2171C834) は既に非アクティブな場合のエラーなので無視
            if error.code != 560_557_684 {
                logger.error("AVAudioSession非アクティブ化エラー: \(error.localizedDescription), Code: \(error.code)")
            }
        }
    }
}

// MARK: - MainActor Implementation

/// MainActorで動作する音声合成実装
@MainActor
private final class SpeechSynthesisImpl: NSObject {
    private let synthesizer = AVSpeechSynthesizer()
    private var stateHandler: ((SpeechSynthesisState) -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ text: String, rate: Float = SpeechConstants.defaultSpeechRate, stateHandler: @escaping (SpeechSynthesisState) -> Void) {
        self.stateHandler = stateHandler

        // 発話の作成
        let utterance = AVSpeechUtterance(string: text)

        // 日本語の音声を設定
        if let voice = AVSpeechSynthesisVoice(language: "ja-JP") {
            utterance.voice = voice
            logger.debug("日本語音声設定成功")
        } else {
            logger.warning("日本語音声が利用できません。デフォルト音声を使用します")
        }

        // 発話速度の調整（ユーザー設定値を適用）
        utterance.rate = rate

        // ピッチの調整
        utterance.pitchMultiplier = SpeechConstants.defaultPitchMultiplier

        // 音量の設定
        utterance.volume = SpeechConstants.defaultVolume

        // 音声合成の開始
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    func isSpeaking() -> Bool {
        synthesizer.isSpeaking
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension SpeechSynthesisImpl: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            stateHandler?(.started)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        let speechStringCount = utterance.speechString.count
        let location = characterRange.location
        let length = characterRange.length

        Task { @MainActor in
            // 進捗率を計算
            let progress = Float(location + length) / Float(speechStringCount)
            stateHandler?(.inProgress(progress))
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            stateHandler?(.finished)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            stateHandler?(.cancelled)
        }
    }
}
