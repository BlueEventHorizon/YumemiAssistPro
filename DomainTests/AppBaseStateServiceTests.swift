//
//  AppBaseStateServiceTests.swift
//  DomainTests
//
//  AppBaseStateServiceのピュアなDomainテスト
//  Created by k_terada on 2025/07/10.
//

import Domain
import Foundation
import Testing
import Tools

struct AppBaseStateServiceTests {
    @Test("AppBaseStateServiceがモックDataStoreで動作する")
    func serviceWithMockDataStore() async throws {
        // Given: モックDataStoreを作成
        let mockDataStore = MockAppBaseStateDataStore()

        // When: モックを注入してサービスを作成
        let service = AppBaseStateService(dataStore: mockDataStore)

        // And: 状態を変更
        await service.changeState(to: .maintenance)

        // Then: モックに配信されていることを確認
        let sentEvents = await mockDataStore.getSentEvents()
        #expect(sentEvents.count == 1)
        #expect(sentEvents.first?.newState == .maintenance)
    }

    @Test("AppBaseStateServiceが複数の状態変更を正しく処理する")
    func serviceHandlesMultipleStateChanges() async throws {
        // Given: モックDataStoreを作成
        let mockDataStore = MockAppBaseStateDataStore()
        let service = AppBaseStateService(dataStore: mockDataStore)

        // When: 複数の状態変更を実行
        await service.changeState(to: .splash)
        await service.changeState(to: .signup)
        await service.changeState(to: .feature)

        // Then: 全ての状態変更が配信されていることを確認
        let sentEvents = await mockDataStore.getSentEvents()
        #expect(sentEvents.count == 3)
        #expect(sentEvents[0].newState == .splash)
        #expect(sentEvents[1].newState == .signup)
        #expect(sentEvents[2].newState == .feature)
    }

    @Test("AppBaseStateServiceのテストモードが動作する")
    func modeEnablement() async throws {
        // Given: モックDataStoreを作成
        let mockDataStore = MockAppBaseStateDataStore()
        let service = AppBaseStateService(dataStore: mockDataStore)

        // When: テストモードを有効にする
        await service.enableTestMode(true)

        // Then: 少し待ってからイベントが生成されることを確認
        try await Task.sleep(nanoseconds: 4_000_000_000) // 4秒待機

        let sentEvents = await mockDataStore.getSentEvents()
        // テストモードでは3秒ごとに状態が変更されるため、4秒後には少なくとも1つのイベントがあるはず
        #expect(sentEvents.count >= 1)

        // テストモードを無効にする
        await service.enableTestMode(false)
    }
}

// MARK: - Mock Implementation

private actor MockAppBaseStateDataStore: AppBaseStateDataStoreType {
    private var sentEvents: [AppBaseStateEvent] = []
    private var continuations: [UUID: AsyncStream<AppBaseStateEvent>.Continuation] = [:]

    func send(_ event: AppBaseStateEvent) async {
        sentEvents.append(event)

        // 購読者に配信
        for continuation in continuations.values {
            continuation.yield(event)
        }
    }

    func eventStream() async -> AsyncStream<AppBaseStateEvent> {
        AsyncStream { continuation in
            let id = UUID()

            Task {
                await self.addContinuation(id: id, continuation: continuation)
            }

            continuation.onTermination = { @Sendable _ in
                Task {
                    await self.removeContinuation(id: id)
                }
            }
        }
    }

    func getSentEvents() async -> [AppBaseStateEvent] {
        sentEvents
    }

    private func addContinuation(id: UUID, continuation: AsyncStream<AppBaseStateEvent>.Continuation) {
        continuations[id] = continuation
    }

    private func removeContinuation(id: UUID) {
        continuations.removeValue(forKey: id)
    }

    init() {}
}
