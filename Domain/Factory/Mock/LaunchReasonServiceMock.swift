//
//  LaunchReasonServiceMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Tools

/// LaunchReasonServiceのMock実装
public actor LaunchReasonServiceMock: LaunchReasonServiceType {
    public func setLaunchReason(_ reason: LaunchReason) async {}

    public func reasonStream() async -> AsyncStream<LaunchReasonEvent> {
        AsyncStream { _ in }
    }

    public init() {}
}
