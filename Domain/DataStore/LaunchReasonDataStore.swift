//
//  LaunchReasonDataStore.swift
//  LaunchReasonEventのデータ管理・永続化・変更通知を担当するDataStore
//
//  Created by k_terada on 2025/07/03.
//

import Foundation
import Tools

/// LaunchReasonEventの永続化・変更通知を担当するDataStoreのプロトコル
public protocol LaunchReasonDataStoreType: Sendable {
    // MARK: - Current State

    /// 最新の起動理由イベントを取得
    var currentEvent: LaunchReasonEvent? { get async }

    // MARK: - History

    /// 起動理由イベント履歴への読み取り専用アクセス
    var eventHistory: any ReadOnlyTimestampedEventHistory<LaunchReasonEvent> { get async }

    // MARK: - Event Stream

    /// 起動理由イベントのAsyncStream
    /// - Returns: LaunchReasonEventのAsyncStream
    func eventStream() async -> AsyncStream<LaunchReasonEvent>

    // MARK: - Data Management

    /// LaunchReasonEventを保存・配信
    /// - Parameter event: 保存するLaunchReasonEvent
    func save(_ event: LaunchReasonEvent) async

    /// 最後の起動理由イベントをクリア
    func clearCurrent() async
}
