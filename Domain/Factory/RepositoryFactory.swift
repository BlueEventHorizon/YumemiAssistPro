//
//  RepositoryFactory.swift
//  TemplateApp
//
//  Created by k_terada on 2025/01/22.
//

import Foundation
import Tools

/// Repository実装を管理するFactory（内部使用のみ）
/// Domain層には公開せず、ServiceFactory内部で使用
@Observable
open class RepositoryFactory {
    public init() {}
}

// MARK: - Mockの例

final class RepositoryFactoryMock: RepositoryFactory {}
