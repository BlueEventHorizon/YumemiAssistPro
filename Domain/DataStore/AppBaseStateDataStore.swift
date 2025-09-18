//
//  AppBaseStateDataStore.swift
//  アプリケーション基底状態管理を担当するDataStore
//
//  Created by k_terada on 2025/07/10.
//

import Foundation
import Tools

/// アプリケーション基底状態イベント
public struct AppBaseStateEvent: Sendable {
    /// 新しい状態
    public let newState: AppBaseState

    /// 初期化メソッド
    /// - Parameter newState: 新しい状態
    public init(newState: AppBaseState) {
        self.newState = newState
    }
}

/// アプリケーション基底状態管理のDataStoreプロトコル
public protocol AppBaseStateDataStoreType: Sendable {
    /// 状態変更を配信
    /// - Parameter event: 配信するアプリ基底状態イベント
    func send(_ event: AppBaseStateEvent) async

    /// 状態変更のストリームを購読
    /// - Returns: AppBaseStateEventのAsyncStream
    func eventStream() async -> AsyncStream<AppBaseStateEvent>
}
