//
//  Spacing.swift
//  BWContactBook
//
//  デザイントークン - スペーシングシステム
//  Created by k_terada on 2025/08/26.
//

import SwiftUI

/// スペーシングシステム定義
public enum Spacing {
    // MARK: - Base Spacing Values

    /// 0px - スペースなし
    public static let none: CGFloat = 0

    /// 2px - 極小スペース
    public static let xxs: CGFloat = 2

    /// 4px - 超小スペース
    public static let xs: CGFloat = 4

    /// 8px - 小スペース
    public static let sm: CGFloat = 8

    /// 12px - 中小スペース
    public static let md: CGFloat = 12

    /// 16px - 標準スペース
    public static let lg: CGFloat = 16

    /// 20px - 大スペース
    public static let xl: CGFloat = 20

    /// 24px - 超大スペース
    public static let xxl: CGFloat = 24

    /// 32px - 極大スペース
    public static let xxxl: CGFloat = 32

    /// 40px - 超極大スペース
    public static let xxxxl: CGFloat = 40

    /// 48px - 巨大スペース
    public static let huge: CGFloat = 48

    /// 64px - 超巨大スペース
    public static let xhuge: CGFloat = 64

    // MARK: - Component Spacing

    /// コンポーネント内部のパディング
    public enum Component {
        /// ボタン内部のパディング
        public static let buttonPaddingHorizontal: CGFloat = 16
        public static let buttonPaddingVertical: CGFloat = 12

        /// カード内部のパディング
        public static let cardPadding: CGFloat = 16
        public static let cardPaddingSmall: CGFloat = 12
        public static let cardPaddingLarge: CGFloat = 20

        /// リストアイテムのパディング
        public static let listItemPadding: CGFloat = 12
        public static let listItemPaddingHorizontal: CGFloat = 16
        public static let listItemPaddingVertical: CGFloat = 8

        /// テキストフィールドのパディング
        public static let textFieldPadding: CGFloat = 12
        public static let textFieldPaddingHorizontal: CGFloat = 14
        public static let textFieldPaddingVertical: CGFloat = 10

        /// アイコンとテキストの間隔
        public static let iconTextSpacing: CGFloat = 8
        public static let iconTextSpacingSmall: CGFloat = 4
        public static let iconTextSpacingLarge: CGFloat = 12
    }

    // MARK: - Layout Spacing

    /// レイアウト用のスペーシング
    public enum Layout {
        /// セクション間のスペース
        public static let sectionSpacing: CGFloat = 24
        public static let sectionSpacingSmall: CGFloat = 16
        public static let sectionSpacingLarge: CGFloat = 32

        /// グリッドのギャップ
        public static let gridGap: CGFloat = 16
        public static let gridGapSmall: CGFloat = 8
        public static let gridGapLarge: CGFloat = 24

        /// スタック内の要素間スペース
        public static let stackSpacing: CGFloat = 8
        public static let stackSpacingSmall: CGFloat = 4
        public static let stackSpacingLarge: CGFloat = 12

        /// ページのマージン
        public static let pageMargin: CGFloat = 16
        public static let pageMarginTablet: CGFloat = 24
        public static let pageMarginDesktop: CGFloat = 32

        /// Safe Area のパディング
        public static let safeAreaPadding: CGFloat = 16
        public static let safeAreaPaddingTop: CGFloat = 20
        public static let safeAreaPaddingBottom: CGFloat = 24
    }

    // MARK: - Inset Values

    /// インセット値（EdgeInsets用）
    public struct Insets {
        /// すべての方向に同じ値
        public static func all(_ value: CGFloat) -> EdgeInsets {
            EdgeInsets(top: value, leading: value, bottom: value, trailing: value)
        }

        /// 水平方向のみ
        public static func horizontal(_ value: CGFloat) -> EdgeInsets {
            EdgeInsets(top: 0, leading: value, bottom: 0, trailing: value)
        }

        /// 垂直方向のみ
        public static func vertical(_ value: CGFloat) -> EdgeInsets {
            EdgeInsets(top: value, leading: 0, bottom: value, trailing: 0)
        }

        /// カスタムインセット
        public static func custom(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) -> EdgeInsets {
            EdgeInsets(top: top, leading: leading, bottom: bottom, trailing: trailing)
        }

        // プリセット
        public static let none = EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        public static let small = EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
        public static let medium = EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)
        public static let large = EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        public static let extraLarge = EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)
    }
}
