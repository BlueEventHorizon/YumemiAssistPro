//
//  LaunchReasonService.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/09.
//

import Foundation
import Tools

public protocol LaunchReasonServiceType: Sendable {
    /// 起動理由を処理してLaunchReasonEventとして保存
    /// - Parameter reason: 起動理由
    func setLaunchReason(_ reason: LaunchReason) async
}

public actor LaunchReasonService: LaunchReasonServiceType {
    /// LaunchReasonEventのデータ管理を担当するDataStore
    let dataStore: LaunchReasonDataStoreType

    public init(dataStore: LaunchReasonDataStoreType) {
        self.dataStore = dataStore

        logger.trace("\(#function)")
    }

    // MARK: - LaunchReasonServiceType Conformance

    /// 起動理由を処理してLaunchReasonEventとして保存
    /// - Parameter reason: 起動理由
    public func setLaunchReason(_ reason: LaunchReason) async {
        // ビジネスロジック: LaunchReason → LaunchReasonEvent 変換
        let event = LaunchReasonEvent(reason: reason)

        // DataStoreに保存・配信を委託
        await dataStore.save(event)

        // ビジネスロジックログ
        logger.info("\("LaunchReason processed: \(reason) -> \(event.reasonTypeName)")")
    }
}
