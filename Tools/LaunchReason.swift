//
//  LaunchReason.swift
//  アプリの起動理由を表現する列挙型
//
//  Created by k2moons on 2025/05/14
//

import Foundation
import UIKit.UIApplication

/// アプリケーションの起動理由を表す列挙型
public enum LaunchReason: Sendable, Equatable {
    /// 通常起動（ユーザーがアプリアイコンをタップして起動）
    case normal

    /// カスタムスキームによるディープリンク起動
    /// - Parameter URL: 起動時に受け取ったURL
    case deepLink(URL)

    /// Universal Links（ユニバーサルリンク）による起動
    /// - Parameter URL: 起動時に受け取ったURL
    case universalLinks(URL)

    /// Spotlight検索（クエリ指定）からの起動
    /// - Parameter query: 検索クエリ文字列
    case spotlightWithQuery(query: String)

    /// Widgetからの起動
    /// - Parameter identifier: Widgetの識別子
    case widget(identifier: String)

    /// Siri Shortcutsからの起動
    /// - Parameter word: 起動時のキーワード
    case intent(word: String)

    /// バックグラウンドアプリ更新からの起動
    case backgroundAppRefresh

    public static func == (lhs: LaunchReason, rhs: LaunchReason) -> Bool {
        switch (lhs, rhs) {
        case (.normal, .normal):
            true
        case let (.deepLink(lhsURL), .deepLink(rhsURL)):
            lhsURL == rhsURL
        case let (.universalLinks(lhsURL), .universalLinks(rhsURL)):
            lhsURL == rhsURL
        case let (.spotlightWithQuery(lhsQuery), .spotlightWithQuery(rhsQuery)):
            lhsQuery == rhsQuery
        case let (.widget(lhsIdentifier), .widget(rhsIdentifier)):
            lhsIdentifier == rhsIdentifier
        case let (.intent(lhsWord), .intent(rhsWord)):
            lhsWord == rhsWord
        case (.backgroundAppRefresh, .backgroundAppRefresh):
            true
        default:
            false
        }
    }
}

// MARK: - Extensions

public extension LaunchReason {
    /// 起動理由のタイプ名を取得
    var reasonTypeName: String {
        switch self {
        case .normal: "通常起動"
        case .deepLink: "ディープリンク"
        case .universalLinks: "Universal Links"
        case .spotlightWithQuery: "Spotlight検索（クエリ）"
        case .widget: "Widget"
        case .intent: "Siri Shortcuts"
        case .backgroundAppRefresh: "バックグラウンド更新"
        }
    }
}
