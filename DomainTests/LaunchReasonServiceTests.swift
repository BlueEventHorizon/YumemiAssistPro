//
//  LaunchReasonServiceTests.swift
//  DomainTests
//
//  LaunchReasonServiceのピュアなDomainテスト
//  Created by k_terada on 2025/07/05.
//

import Domain
import Foundation
import Testing
import Tools

struct LaunchReasonServiceTests {
    @Test("LaunchReasonServiceがモックDataStoreで動作する")
    func serviceWithMockDataStore() async throws {
        // Given: モックDataStoreを作成
        let mockDataStore = MockLaunchReasonDataStore()

        // When: モックを注入してサービスを作成
        let service = LaunchReasonService(dataStore: mockDataStore)

        // And: 起動理由を設定
        await service.setLaunchReason(.normal)

        // Then: モックに保存されていることを確認
        let savedEvents = await mockDataStore.getAllEvents()
        #expect(savedEvents.count == 1)
        #expect(savedEvents.first?.reason == .normal)
    }

    @Test("モックDataStoreを使用したディープリンク動作確認")
    func serviceWithMockDataStoreDeepLink() async throws {
        // Given: モックDataStoreを作成
        let mockDataStore = MockLaunchReasonDataStore()

        // When: モックを注入してサービスを作成
        let service = LaunchReasonService(dataStore: mockDataStore)

        // And: ディープリンクで起動理由を設定
        let deepLinkURL = URL(string: "myapp://test")!
        await service.setLaunchReason(.deepLink(deepLinkURL))

        // Then: モックに保存されていることを確認
        let savedEvents = await mockDataStore.getAllEvents()
        #expect(savedEvents.count == 1)
        #expect(savedEvents.first?.reason == .deepLink(deepLinkURL))
    }
}
