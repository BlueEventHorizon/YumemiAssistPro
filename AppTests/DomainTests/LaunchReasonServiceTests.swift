//
//  LaunchReasonServiceTests.swift
//  App-Domain統合テスト
//
//  Created by k_terada on 2025/07/03.
//

import DI
import Domain
import Foundation
import Testing
import Tools

struct LaunchReasonServiceIntegrationTests {
    @Test("Factoryを使った実際のDataStoreでの動作")
    func serviceWithRealDataStore() async throws {
        // Given: Factoryからサービスを取得（実際のDataStoreが注入される）
        let dataStoreFactory = DataStoreFactory()
        let serviceFactory = ServiceFactory(dataStoreFactory: dataStoreFactory)
        let service = serviceFactory.launchReasonService

        // When: 起動理由を設定
        await service.setLaunchReason(.normal)

        // Then: DataStoreから現在のイベントを取得できることを確認
        let currentEvent = await dataStoreFactory.launchReasonDataStore.currentEvent
        #expect(currentEvent != nil)
        #expect(currentEvent?.reason == .normal)
    }
}
