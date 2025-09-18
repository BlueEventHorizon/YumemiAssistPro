//
//  LaunchReasonEvent.swift
//  アプリケーション起動理由イベントを表現するEntity
//
//  Created by k_terada on 2025/07/03.
//

import Foundation
import Tools

/// アプリケーション起動理由イベント（シンプル版）
public struct LaunchReasonEvent: Sendable, TimestampedEvent, Equatable {
    /// 起動理由
    public let reason: LaunchReason

    /// イベント発生時刻
    public let timestamp: Date

    // MARK: - Initializer

    /// LaunchReasonEventの初期化
    /// - Parameters:
    ///   - reason: 起動理由
    ///   - timestamp: イベント発生時刻（デフォルトは現在時刻）
    public init(
        reason: LaunchReason,
        timestamp: Date = Date()
    ) {
        self.reason = reason
        self.timestamp = timestamp
    }
}

// MARK: - Extensions

public extension LaunchReasonEvent {
    /// 起動理由のタイプ名を取得
    var reasonTypeName: String {
        reason.reasonTypeName
    }

    /// イベントの説明文を取得
    var description: String {
        let timeString = DateFormatter.localizedString(from: timestamp, dateStyle: .none, timeStyle: .medium)
        return "\(reasonTypeName) (\(timeString))"
    }
}
