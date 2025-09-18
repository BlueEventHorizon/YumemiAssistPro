//
//  LaunchReasonDataStoreMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Tools

/// LaunchReasonDataStoreのMock実装
public actor LaunchReasonDataStoreMock: LaunchReasonDataStoreType {
    public var currentEvent: LaunchReasonEvent?

    public var eventHistory: any ReadOnlyTimestampedEventHistory<LaunchReasonEvent> = EventHistory<LaunchReasonEvent>(maxCount: 10)

    public func eventStream() async -> AsyncStream<LaunchReasonEvent> {
        AsyncStream { _ in
        }
    }

    public func save(_ event: LaunchReasonEvent) async {}

    public func clearCurrent() async {}

    public init() {}
}
