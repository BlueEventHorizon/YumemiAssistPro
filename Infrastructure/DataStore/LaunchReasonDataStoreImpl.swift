//
//  LaunchReasonDataStoreImpl.swift
//  LaunchReasonEventのデータ管理・永続化・変更通知の実装
//
//  Created by k_terada on 2025/07/03.
//

import Domain
import Foundation
import Tools

/// LaunchReasonEventの永続化・変更通知を担当するDataStoreの実装
public actor LaunchReasonDataStoreImpl: LaunchReasonDataStoreType {
    // MARK: - Properties

    /// 内部用のEventHistory（直接操作用）
    private let _eventHistory: EventHistory<LaunchReasonEvent>

    /// イベントストリームの継続
    private var streamContinuations: [UUID: AsyncStream<LaunchReasonEvent>.Continuation] = [:]

    // MARK: - Initializer

    /// LaunchReasonDataStoreImplの初期化
    /// - Parameter maxHistoryCount: 履歴の最大保持数（デフォルト50）
    public init(maxHistoryCount: Int = 50) {
        self._eventHistory = EventHistory<LaunchReasonEvent>(maxCount: maxHistoryCount)
    }

    // MARK: - LaunchReasonDataStoreType Conformance

    /// 最新の起動理由イベントを取得
    public var currentEvent: LaunchReasonEvent? {
        get async {
            await _eventHistory.current
        }
    }

    /// 起動理由イベント履歴への読み取り専用アクセス
    public var eventHistory: any ReadOnlyTimestampedEventHistory<LaunchReasonEvent> {
        get async {
            self._eventHistory
        }
    }

    /// 起動理由イベントのAsyncStream
    /// - Returns: LaunchReasonEventのAsyncStream
    public func eventStream() async -> AsyncStream<LaunchReasonEvent> {
        AsyncStream { continuation in
            let id = UUID()

            // 継続を保存
            streamContinuations[id] = continuation

            // 終了時のクリーンアップ
            continuation.onTermination = { [weak self] _ in
                Task { [weak self] in
                    await self?.removeStreamContinuation(id: id)
                }
            }
        }
    }

    /// LaunchReasonEventを保存・配信
    /// - Parameter event: 保存するLaunchReasonEvent
    public func save(_ event: LaunchReasonEvent) async {
        // 履歴に追加
        await _eventHistory.add(event)

        // 全てのストリームにイベントを配信
        for continuation in streamContinuations.values {
            continuation.yield(event)
        }

        // デバッグログ
        logger.info("LaunchReasonEvent saved: \(event.reasonTypeName)")
    }

    /// 最後の起動理由イベントをクリア
    public func clearCurrent() async {
        await _eventHistory.clearCurrent()
        // clearイベントは配信しない（必要に応じて実装）
    }

    // MARK: - Private Methods

    /// ストリーム継続を削除
    private func removeStreamContinuation(id: UUID) {
        streamContinuations.removeValue(forKey: id)
    }
}
