import Foundation
@preconcurrency import Speech
import Tools

// MARK: - Apple Framework Extension

/// Apple固有型との変換
private extension SpeechAuthorizationStatus {
    init(from sfStatus: SFSpeechRecognizerAuthorizationStatus) {
        switch sfStatus {
        case .notDetermined:
            self = .notDetermined
        case .authorized:
            self = .authorized
        case .denied:
            self = .denied
        case .restricted:
            self = .restricted
        @unknown default:
            self = .denied
        }
    }
}

// MARK: - Service Implementation

/// 音声認識サービスの実装
public actor SpeechRecognitionService: SpeechRecognitionServiceType {
    private let speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()

    /// 認識結果を配信するためのContinuation
    private var resultContinuation: AsyncStream<SpeechRecognitionResult>.Continuation?

    /// エラー状態を保持
    private var lastError: Error?

    public init() {
        // 日本語の音声認識を初期化
        self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "ja-JP"))

        // 初期化時に利用可能性をログ出力
        if let recognizer = speechRecognizer {
            logger.info("音声認識初期化: 利用可能=\(recognizer.isAvailable), ロケール=ja-JP")

            // カスタム語彙を設定
            Task {
                await setupCustomVocabulary(for: recognizer)
            }
        } else {
            logger.error("音声認識初期化失敗: SFSpeechRecognizerの作成に失敗")
        }
    }

    public func authorizationStatus() async -> SpeechAuthorizationStatus {
        let status = SFSpeechRecognizer.authorizationStatus()
        logger.debug("音声認識権限状態: \(String(describing: status))")
        return SpeechAuthorizationStatus(from: status)
    }

    public func requestAuthorization() async -> SpeechAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                logger.info("音声認識権限リクエスト結果: \(String(describing: status))")
                continuation.resume(returning: SpeechAuthorizationStatus(from: status))
            }
        }
    }

    public func startRecognition() async throws {
        logger.info("音声認識開始処理を開始")

        // 権限チェック
        let status = await authorizationStatus()
        guard status == .authorized else {
            logger.error("音声認識権限がありません: \(String(describing: status))")
            throw SpeechRecognitionError.notAuthorized
        }

        // 音声認識器の可用性チェック
        guard let recognizer = speechRecognizer else {
            logger.error("音声認識器が初期化されていません")
            throw SpeechRecognitionError.recognizerNotAvailable
        }

        guard recognizer.isAvailable else {
            logger.error("音声認識器が利用できません")
            throw SpeechRecognitionError.recognizerNotAvailable
        }

        logger.debug("音声認識器の準備完了")

        // 既存のタスクがあれば停止
        await stopRecognition()

        // オーディオセッションの設定
        let audioSession = AVAudioSession.sharedInstance()
        do {
            // 既存のセッションを一度非アクティブ化（playbackカテゴリーの場合）
            if audioSession.category == .playback {
                try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
                logger.debug("既存のplaybackセッションを非アクティブ化")
            }

            // 音声認識用の設定（.playAndRecordを使用し、.measurementを.defaultに変更）
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            logger.debug("AVAudioSession設定成功: カテゴリ=\(audioSession.category.rawValue), モード=\(audioSession.mode.rawValue)")

            // 現在のオーディオルートを確認
            let currentRoute = audioSession.currentRoute
            logger.debug("オーディオルート - 入力: \(currentRoute.inputs.map(\.portName)), 出力: \(currentRoute.outputs.map(\.portName))")
        } catch {
            logger.error("AVAudioSession設定エラー: \(error)")

            // エラーコード-50の場合は、より単純な設定で再試行
            if let nsError = error as NSError?, nsError.code == -50 {
                do {
                    logger.info("シンプルな設定で再試行中...")
                    try audioSession.setCategory(.playAndRecord)
                    try audioSession.setActive(true)
                    logger.debug("AVAudioSession設定成功（シンプル設定）")
                } catch {
                    throw SpeechRecognitionError.audioEngineError("オーディオセッション設定失敗: \(error.localizedDescription)")
                }
            } else {
                throw SpeechRecognitionError.audioEngineError("オーディオセッション設定失敗: \(error.localizedDescription)")
            }
        }

        // 認識リクエストの作成
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else {
            throw SpeechRecognitionError.recognitionTaskError("認識リクエストの作成に失敗しました")
        }

        // リアルタイム結果を返すように設定
        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = false

        // タスクヒントを設定（音声認識の精度向上）
        recognitionRequest.taskHint = .unspecified

        // コンテキスト情報を追加（固有名詞や専門用語を含める）
        // 「ゆみ」と誤認識されやすい「ゆめみ」を複数のバリエーションで登録
        recognitionRequest.contextualStrings = [
            // 会社名のバリエーション
            "ゆめみ", "ユメミ", "YUMEMI", "株式会社ゆめみ",
            "ゆめみの", "ゆめみについて", "ゆめみのこと",

            // よく使われるフレーズ
            "ゆめみの制度", "ゆめみの働き方", "ゆめみのポリシー",
            "ゆめみの組織", "ゆめみの理念", "ゆめみの価値観",
            "フルリモ仕放題", "有給取り放題", "マナファン", "まなびファンディング",

            // 技術用語
            "MCP", "API", "AI", "Claude", "Anthropic",

            // 一般的な会話
            "こんにちは", "教えてください", "について", "説明して"
        ]

        // オーディオ入力の設定
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        // フォーマットの妥当性を確認
        guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else {
            logger.error("無効な録音フォーマット: サンプルレート=\(recordingFormat.sampleRate), チャンネル数=\(recordingFormat.channelCount)")
            throw SpeechRecognitionError.audioEngineError("無効な録音フォーマット")
        }

        logger.debug("録音フォーマット: サンプルレート=\(recordingFormat.sampleRate), チャンネル数=\(recordingFormat.channelCount)")

        // 既存のtapがある場合は削除
        inputNode.removeTap(onBus: 0)

        // バッファサイズを大きくして、より多くのオーディオデータを取得
        inputNode.installTap(onBus: 0, bufferSize: 4_096, format: recordingFormat) { [weak self] buffer, _ in
            guard let self else { return }
            Task { @Sendable in
                await self.appendAudioBuffer(buffer)
            }
        }

        // オーディオエンジンの開始
        do {
            audioEngine.prepare()
            try audioEngine.start()
            logger.debug("AudioEngine開始成功")
        } catch {
            logger.error("AudioEngine開始エラー: \(error)")
            // オーディオセッションを非アクティブ化
            try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            throw SpeechRecognitionError.audioEngineError("オーディオエンジン開始失敗: \(error.localizedDescription)")
        }

        // 認識タスクの開始
        logger.debug("音声認識タスクを開始")
        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self else { return }

            Task { @Sendable in
                if let result {
                    await self.handleRecognitionResult(result)
                }

                // エラーがあっても、結果がある場合は処理を続ける
                if let error, result == nil {
                    await self.handleRecognitionError(error)
                }
            }
        }

        logger.info("音声認識が正常に開始されました")
    }

    public func stopRecognition() async {
        logger.info("音声認識を停止中")

        // オーディオエンジンの停止
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
            logger.debug("AudioEngine停止")
        }

        // 認識リクエストの終了
        if let request = recognitionRequest {
            request.endAudio()
            recognitionRequest = nil
            logger.debug("認識リクエスト終了")
        }

        // 認識タスクのキャンセル
        if let task = recognitionTask {
            task.cancel()
            recognitionTask = nil
            logger.debug("認識タスクキャンセル")
        }

        // オーディオセッションの非アクティブ化
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            logger.debug("AVAudioSession非アクティブ化成功")
        } catch {
            logger.error("AVAudioSession非アクティブ化エラー: \(error)")
        }

        // ストリームの終了
        resultContinuation?.finish()
        resultContinuation = nil

        // エラー状態をクリア
        lastError = nil

        logger.info("音声認識停止完了")
    }

    public func recognitionResultStream() async -> AsyncStream<SpeechRecognitionResult> {
        AsyncStream { continuation in
            self.resultContinuation = continuation

            // 既存のエラーがあれば即座に送信
            if let error = self.lastError {
                let errorResult = SpeechRecognitionResult(
                    text: "[前回のエラー: \(error.localizedDescription)]",
                    isFinal: true,
                    confidence: 0.0
                )
                continuation.yield(errorResult)
            }
        }
    }

    // MARK: - Private Methods

    private func appendAudioBuffer(_ buffer: AVAudioPCMBuffer) async {
        recognitionRequest?.append(buffer)
    }

    private func handleRecognitionResult(_ result: SFSpeechRecognitionResult) async {
        // デバッグログを追加
        logger.debug("認識結果受信: テキスト=\(result.bestTranscription.formattedString), 最終結果=\(result.isFinal)")

        // 句読点を追加したテキストを生成
        let textWithPunctuation = addPunctuationBasedOnPauses(transcription: result.bestTranscription)

        // デバッグ用に句読点追加後のテキストもログ出力
        if textWithPunctuation != result.bestTranscription.formattedString {
            logger.debug("句読点追加後: \(textWithPunctuation)")
        }

        let recognitionResult = SpeechRecognitionResult(
            text: textWithPunctuation,
            isFinal: result.isFinal,
            confidence: result.bestTranscription.segments.map(\.confidence).reduce(0, +) / Float(max(result.bestTranscription.segments.count, 1))
        )

        resultContinuation?.yield(recognitionResult)

        // 最終結果の場合は認識を停止
        if result.isFinal {
            await stopRecognition()
        }
    }

    /// 音声の間（ポーズ）に基づいて句読点を追加
    private func addPunctuationBasedOnPauses(transcription: SFTranscription) -> String {
        // セグメント情報をデバッグ出力
        logger.debug("セグメント数: \(transcription.segments.count)")

        var resultText = ""
        var previousSegmentEnd: TimeInterval = 0

        for (index, segment) in transcription.segments.enumerated() {
            // セグメント情報をログ出力
            logger.debug("セグメント[\(index)]: テキスト=\(segment.substring), 開始時刻=\(segment.timestamp), 長さ=\(segment.duration)")

            // 前のセグメントとの間隔を計算
            let pauseDuration = segment.timestamp - previousSegmentEnd

            // 間隔をログ出力
            if index > 0 {
                logger.debug("セグメント間隔: \(pauseDuration)秒")
            }

            // 最初のセグメントでない場合、間隔に応じて句読点を追加
            if index > 0 {
                if pauseDuration > 1.0 {
                    // 1秒以上の間隔 → 句点（。）
                    resultText += "。"
                    logger.debug("句点を追加")
                } else if pauseDuration > 0.5 {
                    // 0.5秒以上の間隔 → 読点（、）
                    resultText += "、"
                    logger.debug("読点を追加")
                } else if pauseDuration > 0.2 {
                    // 0.2秒以上の間隔 → スペース
                    resultText += " "
                    logger.debug("スペースを追加")
                }
            }

            // セグメントのテキストを追加
            resultText += segment.substring

            // 次の計算のために終了時刻を記録
            previousSegmentEnd = segment.timestamp + segment.duration
        }

        // 最後に句点を追加（最終結果の場合のみ）
        if transcription.segments.last?.confidence ?? 0 > 0.8, !resultText.hasSuffix("。"), !resultText.hasSuffix("、") {
            resultText += "。"
            logger.debug("文末に句点を追加")
        }

        return resultText
    }

    private func handleRecognitionError(_ error: Error) async {
        // エラーログ出力
        logger.error("音声認識エラー: \(error.localizedDescription)")

        // NSErrorとして詳細情報を取得
        let nsError = error as NSError
        logger.error("エラーコード: \(nsError.code), ドメイン: \(nsError.domain)")
        logger.error("詳細情報: \(nsError.userInfo)")

        // キャンセルエラーの場合は無視（ユーザーが手動で停止した場合）
        if nsError.code == 301 && nsError.domain == "kLSRErrorDomain" {
            logger.info("音声認識がキャンセルされました（ユーザー操作）")
            return
        }

        // エラーを保持
        lastError = error

        // "No speech detected"エラーの場合は、継続を促すメッセージを表示
        let errorMessage: String
        if error.localizedDescription.contains("No speech detected") || (nsError.code == 1_110 && nsError.domain == "kAFAssistantErrorDomain") {
            errorMessage = "[音声が検出されませんでした。もう一度お試しください]"
            logger.info("音声未検出 - 認識を継続します")

            // このエラーの場合は認識を停止しない（ユーザーが手動で停止するまで継続）
            resultContinuation?.yield(SpeechRecognitionResult(
                text: errorMessage,
                isFinal: false, // 最終結果ではない
                confidence: 0.0
            ))

            // 認識タスクは終了しているが、ユーザーが手動で停止するまでエンジンは動かし続ける
            return
        } else {
            errorMessage = "[エラー: \(error.localizedDescription)]"
        }

        // その他のエラーをストリームに送信（最終結果として）
        let errorResult = SpeechRecognitionResult(
            text: errorMessage,
            isFinal: true,
            confidence: 0.0
        )
        resultContinuation?.yield(errorResult)

        // 認識を停止
        await stopRecognition()
    }

    /// カスタム語彙を設定
    private func setupCustomVocabulary(for recognizer: SFSpeechRecognizer) async {
        // iOS 17では主にcontextualStringsを使用
        // SFSpeechLanguageModelの直接的な使用は限定的
        logger.info("カスタム語彙設定: contextualStringsを使用")
    }
}
