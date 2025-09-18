//
//  MockLaunchReasonDataStore.swift
//  DomainTests
//
//  LaunchReasonServiceテスト用のモックDataStore
//  Created by k_terada on 2025/07/05.
//

import Domain
import Foundation
import Tools

/// テスト用のモックDataStore
public actor MockLaunchReasonDataStore: LaunchReasonDataStoreType {
    private var events: [LaunchReasonEvent] = []
    private var _current: LaunchReasonEvent?

    public var currentEvent: LaunchReasonEvent? {
        get async { _current }
    }

    public var eventHistory: any ReadOnlyTimestampedEventHistory<LaunchReasonEvent> {
        get async {
            // 簡易的な実装
            fatalError("Not implemented for test")
        }
    }

    public func eventStream() async -> AsyncStream<LaunchReasonEvent> {
        AsyncStream { _ in
            // テスト用の簡易実装
        }
    }

    public func save(_ event: LaunchReasonEvent) async {
        events.append(event)
        _current = event
    }

    public func clearCurrent() async {
        _current = nil
    }

    // テスト用ヘルパー
    public func getAllEvents() async -> [LaunchReasonEvent] {
        events
    }

    public init() {}
}
