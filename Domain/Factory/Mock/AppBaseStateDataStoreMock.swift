//
//  AppBaseStateDataStoreMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Tools

/// AppBaseStateDataStoreのMock実装
public actor AppBaseStateDataStoreMock: AppBaseStateDataStoreType {
    public func send(_ event: AppBaseStateEvent) async {}

    public func eventStream() async -> AsyncStream<AppBaseStateEvent> {
        AsyncStream { _ in }
    }

    public init() {}
}
