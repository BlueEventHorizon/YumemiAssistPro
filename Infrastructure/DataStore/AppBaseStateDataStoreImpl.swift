//
//  AppBaseStateDataStoreImpl.swift
//  アプリケーション基底状態管理のDataStore実装
//
//  Created by k_terada on 2025/07/10.
//

import Domain
import Foundation
import Tools

/// アプリケーション基底状態管理のDataStore実装
public actor AppBaseStateDataStoreImpl: AppBaseStateDataStoreType {
    // MARK: - Properties

    /// AsyncStreamの継続管理（IDで管理）
    private var continuations: [UUID: AsyncStream<AppBaseStateEvent>.Continuation] = [:]

    // MARK: - Initializer

    /// AppBaseStateDataStoreImplの初期化
    public init() {
        logger.trace("\(#function)")
    }

    // MARK: - AppBaseStateDataStoreType Conformance

    /// 状態変更を配信
    /// - Parameter event: 配信するアプリ基底状態イベント
    public func send(_ event: AppBaseStateEvent) async {
        logger.trace("\(#function): \(event.newState.name)")

        // 購読者に配信
        for continuation in continuations.values {
            continuation.yield(event)
        }

        logger.debug("AppBaseStateEvent distributed: \(event.newState.name)")
    }

    /// 状態変更のストリームを購読
    /// - Returns: AppBaseStateEventのAsyncStream
    public func eventStream() async -> AsyncStream<AppBaseStateEvent> {
        logger.trace("\(#function)")

        return AsyncStream { continuation in
            let id = UUID()

            Task {
                await self.addContinuation(id: id, continuation: continuation)
            }

            // ストリーム終了時の処理
            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.removeContinuation(id: id)
                }
            }
        }
    }

    // MARK: - Private Methods

    /// 継続を追加
    /// - Parameters:
    ///   - id: 継続のID
    ///   - continuation: 追加する継続
    private func addContinuation(id: UUID, continuation: AsyncStream<AppBaseStateEvent>.Continuation) {
        continuations[id] = continuation
        logger.trace("Continuation added. Active continuations: \(self.continuations.count)")
    }

    /// 継続を削除
    /// - Parameter id: 削除する継続のID
    private func removeContinuation(id: UUID) {
        continuations.removeValue(forKey: id)
        logger.trace("Continuation removed. Active continuations: \(self.continuations.count)")
    }
}
