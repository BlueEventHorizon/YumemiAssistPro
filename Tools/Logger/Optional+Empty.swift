//
//  Optional+Empty.swift
//  Tools
//
//  Created by k_terada on 2025/06/07.
//

import Foundation

/// isEmpty プロパティを持つ型のプロトコル
public protocol EmptyCheckable {
    var isEmpty: Bool { get }
}

// 標準ライブラリの型をEmptyCheckableに準拠させる
extension String: EmptyCheckable {}
extension Array: EmptyCheckable {}
extension Set: EmptyCheckable {}
extension Dictionary: EmptyCheckable {}

public extension Optional where Wrapped: EmptyCheckable {
    /// オプショナル値が非空（nilでなく、かつ空でない）かどうかを判定します
    /// - Returns: オプショナル値がnilでなく、かつisEmptyがfalseの場合はtrue、それ以外はfalse
    var isNotEmpty: Bool {
        !isEmpty
    }

    var isEmpty: Bool {
        switch self {
        case .none:
            true
        case let .some(value):
            value.isEmpty
        }
    }
}
