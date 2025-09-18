//
//  Theme.swift
//  BWContactBook
//
//  セマンティックデザインシステム - AppTheme改善版
//  Created by k_terada on 2025/08/30.
//

import SwiftUI

/// セマンティック階層化されたデザインシステム
/// 用途別にカテゴリ化された直感的なAPI
public struct Theme: Sendable {
    // MARK: - Initialization

    public init() {}

    // MARK: - Colors

    /// ステータス関連の色定義
    public struct Status {
        public static let success = Colors.primary500 // 成功を表す緑
        public static let warning = Colors.warningAmber500 // 警告を表すオレンジイエロー
        public static let error = Colors.errorRed500 // エラーを表す赤
        public static let info = Colors.infoBlue500 // 情報を表す青
    }

    /// ボタン関連の色定義
    public struct Button {
        public static let primary = Colors.secondary600 // プライマリボタン - ブルーグレー
        public static let primaryLight = Colors.secondary300 // プライマリボタン - ライト
        public static let primaryDark = Colors.secondary800 // プライマリボタン - ダーク
        public static let secondary = Colors.accentCoral500 // セカンダリボタン - コーラルオレンジ
        public static let textOnPrimary = Colors.neutral0 // プライマリボタン上のテキスト
        public static let textOnSecondary = Colors.neutral0 // セカンダリボタン上のテキスト
        public static let iconNormal = Colors.primary500 // アイコンボタン通常時
        public static let iconSelected = Colors.accentOrange500 // アイコンボタン選択時
    }

    /// テキスト関連の色定義
    public struct Text {
        public static let primary = Colors.neutral850 // プライマリテキスト - 濃いグレー
        public static let secondary = Colors.neutral650 // セカンダリテキスト - 中間グレー
        public static let tertiary = Colors.neutral500 // 三次テキスト - 薄いグレー（中間グレーに統一）
        public static let disabled = Colors.neutral350 // 無効テキスト - 非常に薄いグレー
        public static let primaryOnDark = Colors.neutral0 // ダーク背景上のプライマリテキスト
    }

    /// サーフェス関連の色定義
    public struct Surface {
        public static let background = Colors.neutral100 // アプリ全体の背景
        public static let backgroundDark = Colors.neutral900 // ダークモード背景（ニュートラルに統一）
        public static let card = Colors.neutral0 // カード背景
        public static let cardElevated = Colors.neutral50 // 浮き上がったカード背景
        public static let overlay = Colors.neutral1000 // オーバーレイ背景（透明度付き）
        public static let neutral = Colors.neutral0 // ニュートラル背景
        public static let neutralLight = Colors.neutral075 // ライトニュートラル背景
        public static let neutralMedium = Colors.neutral225 // 中間ニュートラル背景
        public static let separator = Colors.neutral225 // セパレーター背景
    }

    /// アクション・アクセント関連の色定義
    public struct Action {
        public static let accent = Colors.primary500 // アクセント（プライマリ）
        public static let success = Colors.primary500 // 成功アクション
        public static let error = Colors.errorRed500 // エラー・削除アクション
    }

    /// 選択状態関連の色定義
    public struct Selection {
        public static let accent = Colors.accentOrange500 // 選択アクセント（オレンジ）
        public static let background = Colors.accentOrange50 // 選択背景
    }

    /// ボーダー・境界線関連の色定義
    public struct Border {
        public static let strong = Colors.neutral300 // 強調境界線
    }

    /// グラデーション関連の色定義
    public struct Gradient {
        public static let primaryStart = Colors.primary500 // プライマリグラデーション開始
        public static let primaryEnd = Colors.primary400 // プライマリグラデーション終了
    }

    /// セグメントコントロール関連の色定義
    public struct Segment {
        public static let background = Colors.neutral300 // セグメント背景・境界線
        public static let selectedBackground = Colors.neutral700 // 選択時背景
    }

    /// ダイヤルパッド関連の色定義
    public struct Dial {
        public static let buttonNormal = Colors.secondary500 // 通常ダイヤルボタン
        public static let buttonClear = Colors.warningAmber500 // クリアボタン
        public static let buttonDisabled = Colors.neutral500 // 無効ボタン
    }

    /// リスト項目関連の色定義
    public struct ListItem {
        public static let background = Colors.neutral300 // 通常背景
        public static let backgroundSelected = Colors.neutral700 // 選択時背景
        public static let border = Colors.neutral400 // 境界線
        public static let borderSelected = Colors.neutral800 // 選択時境界線
    }

    /// ボタン状態関連の色定義
    public struct ButtonState {
        public static let disabledStart = Colors.neutral400 // 無効ボタングラデーション開始
        public static let disabledEnd = Colors.neutral500 // 無効ボタングラデーション終了
        public static let loadingStart = Colors.primary400 // ローディングボタングラデーション開始
        public static let loadingEnd = Colors.primary500 // ローディングボタングラデーション終了
        public static let secondaryBackground = Colors.neutral0 // セカンダリボタン背景（アウトライン: ニュートラル）
        public static let secondaryBorder = Colors.neutral600 // セカンダリボタン境界線（ニュートラル）
        public static let secondaryText = Colors.neutral600 // セカンダリボタンテキスト（ニュートラル）
    }

    /// アクティブアクション関連の色定義（設定ボタンなど）
    public struct ActiveAction {
        public static let tint = Colors.primary500 // アクティブアクション色（設定ボタン等）
    }

    /// サイドバー関連の色定義
    public struct Sidebar {
        public static let backgroundStart = Colors.secondary500 // サイドバー背景グラデーション開始
        public static let backgroundEnd = Colors.secondary600 // サイドバー背景グラデーション終了
        public static let overlayStart = Colors.primary200 // サイドバーオーバーレイ開始
        public static let overlayEnd = Colors.primary300 // サイドバーオーバーレイ終了
        public static let addButtonBackground = Colors.neutral300 // 追加ボタン背景
    }

    // MARK: - Layout

    /// レイアウト関連の定義
    public struct Layout {
        /// 角丸半径の定義
        public struct CornerRadius {
            public static let xs: CGFloat = 4
            public static let sm: CGFloat = 6
            public static let md: CGFloat = 8
            public static let lg: CGFloat = 12
            public static let xl: CGFloat = 16
            public static let xxl: CGFloat = 20
            public static let full: CGFloat = 9_999 // 完全な円形
        }

        /// サイズ関連の定義
        public struct Size {
            // ボタン高さ（ButtonSizeで使用される実際の値）
            public static let buttonSmall: CGFloat = 36 // 小ボタン高さ
            public static let buttonMedium: CGFloat = 44 // 中ボタン高さ
            public static let buttonLarge: CGFloat = 52 // 大ボタン高さ
            public static let buttonExtraLarge: CGFloat = 60 // 特大ボタン高さ

            // アイコンサイズ（ButtonSizeで使用される実際の値）
            public static let iconSmall: CGFloat = 14 // 小アイコン
            public static let iconMedium: CGFloat = 18 // 中アイコン
            public static let iconLarge: CGFloat = 22 // 大アイコン
            public static let iconExtraLarge: CGFloat = 28 // 特大アイコン

            // アバターサイズ
            public static let avatarSmall: CGFloat = 32 // 小アバター
            public static let avatarMedium: CGFloat = 40 // 中アバター
            public static let avatarLarge: CGFloat = 56 // 大アバター
            public static let avatarExtraLarge: CGFloat = 80 // 特大アバター
        }

        /// スペーシング関連の定義
        public struct Spacing {
            // 基本スペーシング
            public static let extraSmall: CGFloat = 2 // 極小スペース
            public static let small: CGFloat = 4 // 小スペース
            public static let medium: CGFloat = 8 // 中スペース
            public static let large: CGFloat = 12 // 大スペース
            public static let extraLarge: CGFloat = 16 // 特大スペース
            public static let doubleExtraLarge: CGFloat = 20 // 超特大スペース
            public static let tripleExtraLarge: CGFloat = 24 // 極特大スペース
            public static let massive: CGFloat = 32 // 巨大スペース

            // レイアウト専用スペーシング
            public static let contentPadding: CGFloat = 16 // コンテンツパディング
            public static let cardPadding: CGFloat = 16 // カードパディング
            public static let listItemPadding: CGFloat = 12 // リスト項目パディング
            public static let sectionSpacing: CGFloat = 24 // セクション間スペーシング
        }
    }

    // MARK: - Typography

    /// タイポグラフィ関連の定義
    public struct Typography {
        /// ボタンフォントの定義
        public struct Button {
            public static let large = Font.system(size: 17, weight: .semibold)
            public static let medium = Font.system(size: 15, weight: .semibold)
            public static let small = Font.system(size: 13, weight: .semibold)
        }

        /// ボディテキストフォントの定義
        public struct Body {
            public static let large = Font.system(size: 17, weight: .regular) // ボディ大
            public static let medium = Font.system(size: 15, weight: .regular) // ボディ中
            public static let small = Font.system(size: 13, weight: .regular) // ボディ小
        }

        /// タイトルフォントの定義
        public struct Title {
            public static let large = Font.system(size: 28, weight: .bold, design: .rounded) // タイトル大
            public static let medium = Font.system(size: 24, weight: .semibold, design: .rounded) // タイトル中
            public static let small = Font.system(size: 20, weight: .semibold, design: .rounded) // タイトル小
        }

        /// キャプションフォントの定義
        public struct Caption {
            public static let regular = Font.system(size: 12, weight: .regular) // キャプション通常
            public static let bold = Font.system(size: 12, weight: .semibold) // キャプション太字
        }
    }
}
