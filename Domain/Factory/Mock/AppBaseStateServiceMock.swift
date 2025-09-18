//
//  AppBaseStateServiceMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Tools

/// AppBaseStateServiceのMock実装
public actor AppBaseStateServiceMock: AppBaseStateServiceType {
    public func changeState(to state: AppBaseState) async {}

    public func stateStream() async -> AsyncStream<AppBaseStateEvent> {
        AsyncStream { _ in }
    }

    public init() {}
}
