//
//  AppBaseStateService.swift
//  アプリケーション基底状態のビジネスロジックを担当するサービス
//
//  Created by k_terada on 2025/07/10.
//

import Foundation
import Tools

/// アプリケーション基底状態サービスのプロトコル
public protocol AppBaseStateServiceType: Sendable {
    /// 状態を変更する
    /// - Parameter state: 新しい状態
    func changeState(to state: AppBaseState) async

    /// 状態変更のストリームを購読
    /// - Returns: AppBaseStateEventのAsyncStream
    func stateStream() async -> AsyncStream<AppBaseStateEvent>
}

/// アプリケーション基底状態のビジネスロジックを担当するサービス
public actor AppBaseStateService: AppBaseStateServiceType {
    // MARK: - Properties

    /// AppBaseStateEventのデータ管理を担当するDataStore
    let dataStore: AppBaseStateDataStoreType

    // MARK: - Initializer

    /// AppBaseStateServiceの初期化
    /// - Parameter dataStore: DataStoreの実装
    public init(dataStore: AppBaseStateDataStoreType) {
        self.dataStore = dataStore
        logger.trace("\(#function)")
    }

    // MARK: - AppBaseStateServiceType Conformance

    /// 状態を変更する
    /// - Parameter state: 新しい状態
    public func changeState(to state: AppBaseState) async {
        logger.trace("\(#function): \(state.name)")

        // ビジネスロジック: AppBaseState → AppBaseStateEvent 変換
        let event = AppBaseStateEvent(newState: state)

        // DataStoreに配信を委託
        await dataStore.send(event)

        // ビジネスロジックログ
        logger.info("App base state changed: \(state.name)")
    }

    /// 状態変更のストリームを購読
    /// - Returns: AppBaseStateEventのAsyncStream
    public func stateStream() async -> AsyncStream<AppBaseStateEvent> {
        logger.trace("\(#function)")
        return await dataStore.eventStream()
    }
}
