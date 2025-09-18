//
//  Shadows.swift
//  BWContactBook
//
//  デザイントークン - シャドウシステム
//  Created by k_terada on 2025/08/26.
//

import SwiftUI

/// シャドウシステム定義
public enum Shadows {
    // MARK: - Shadow Definitions

    /// シャドウなし
    public static let none = ShadowStyle(
        color: Color.clear,
        radius: 0,
        x: 0,
        y: 0
    )

    /// 極小シャドウ（ほんのり浮いている）
    public static let xs = ShadowStyle(
        color: Color.black.opacity(0.08),
        radius: 2,
        x: 0,
        y: 1
    )

    /// 小シャドウ（軽く浮いている）
    public static let sm = ShadowStyle(
        color: Color.black.opacity(0.1),
        radius: 4,
        x: 0,
        y: 2
    )

    /// 中シャドウ（標準的な浮き）
    public static let md = ShadowStyle(
        color: Color.black.opacity(0.12),
        radius: 8,
        x: 0,
        y: 4
    )

    /// 大シャドウ（しっかり浮いている）
    public static let lg = ShadowStyle(
        color: Color.black.opacity(0.15),
        radius: 12,
        x: 0,
        y: 6
    )

    /// 極大シャドウ（高く浮いている）
    public static let xl = ShadowStyle(
        color: Color.black.opacity(0.18),
        radius: 16,
        x: 0,
        y: 8
    )

    /// 超極大シャドウ（モーダル等）
    public static let xxl = ShadowStyle(
        color: Color.black.opacity(0.22),
        radius: 24,
        x: 0,
        y: 12
    )

    // MARK: - Specialized Shadows

    /// カード用シャドウ
    public static let card = ShadowStyle(
        color: Color.black.opacity(0.08),
        radius: 6,
        x: 0,
        y: 3
    )

    /// カード（ホバー時）用シャドウ
    public static let cardHover = ShadowStyle(
        color: Color.black.opacity(0.12),
        radius: 10,
        x: 0,
        y: 5
    )

    /// ボタン用シャドウ
    public static let button = ShadowStyle(
        color: Color.black.opacity(0.15),
        radius: 4,
        x: 0,
        y: 2
    )

    /// ボタン（押下時）用シャドウ
    public static let buttonPressed = ShadowStyle(
        color: Color.black.opacity(0.1),
        radius: 2,
        x: 0,
        y: 1
    )

    /// フローティングアクションボタン用シャドウ
    public static let fab = ShadowStyle(
        color: Color.black.opacity(0.2),
        radius: 12,
        x: 0,
        y: 6
    )

    /// モーダル/ダイアログ用シャドウ
    public static let modal = ShadowStyle(
        color: Color.black.opacity(0.25),
        radius: 32,
        x: 0,
        y: 16
    )

    /// ナビゲーションバー用シャドウ
    public static let navigationBar = ShadowStyle(
        color: Color.black.opacity(0.06),
        radius: 3,
        x: 0,
        y: 1
    )

    /// タブバー用シャドウ
    public static let tabBar = ShadowStyle(
        color: Color.black.opacity(0.08),
        radius: 4,
        x: 0,
        y: -2
    )

    // MARK: - Colored Shadows

    /// オレンジ色のシャドウ（プライマリカラー）
    public static let orange = ShadowStyle(
        color: Color(hex: "#FF6B35").opacity(0.25),
        radius: 12,
        x: 0,
        y: 4
    )

    /// ティール色のシャドウ（セカンダリカラー）
    public static let teal = ShadowStyle(
        color: Color(hex: "#2C3E50").opacity(0.25),
        radius: 12,
        x: 0,
        y: 4
    )

    /// 成功色のシャドウ
    public static let success = ShadowStyle(
        color: Color(hex: "#4CAF50").opacity(0.25),
        radius: 8,
        x: 0,
        y: 3
    )

    /// エラー色のシャドウ
    public static let error = ShadowStyle(
        color: Color(hex: "#F44336").opacity(0.25),
        radius: 8,
        x: 0,
        y: 3
    )

    // MARK: - Inner Shadows (インセットシャドウ)

    /// 内側シャドウ（凹んでいる効果）
    public static let innerSm = ShadowStyle(
        color: Color.black.opacity(0.06),
        radius: 2,
        x: 0,
        y: -1
    )

    public static let innerMd = ShadowStyle(
        color: Color.black.opacity(0.08),
        radius: 4,
        x: 0,
        y: -2
    )

    public static let innerLg = ShadowStyle(
        color: Color.black.opacity(0.1),
        radius: 6,
        x: 0,
        y: -3
    )
}

// MARK: - ShadowStyle

/// シャドウスタイル構造体
public struct ShadowStyle: Sendable {
    public let color: Color
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat

    /// ViewModifierとして適用
    public func apply(to view: some View) -> some View {
        view.shadow(color: color, radius: radius, x: x, y: y)
    }

    /// 複数のシャドウを組み合わせる（より深いシャドウ効果）
    public static func layered(_ shadows: ShadowStyle...) -> some View {
        EmptyView()
            .overlay(
                ForEach(0..<shadows.count, id: \.self) { index in
                    Color.clear
                        .shadow(
                            color: shadows[index].color,
                            radius: shadows[index].radius,
                            x: shadows[index].x,
                            y: shadows[index].y
                        )
                }
            )
    }
}

// MARK: - View Extension

public extension View {
    /// シャドウスタイルを適用
    func shadowStyle(_ style: ShadowStyle) -> some View {
        self.shadow(
            color: style.color,
            radius: style.radius,
            x: style.x,
            y: style.y
        )
    }

    /// エレベーション（Material Design風）
    func elevation(_ level: ElevationLevel) -> some View {
        self.shadowStyle(level.shadow)
    }
}

// MARK: - Elevation Levels

/// エレベーションレベル（Material Design準拠）
public enum ElevationLevel {
    case z0 // フラット
    case z1 // わずかに浮いている
    case z2 // カード
    case z3 // ボタン
    case z4 // FAB（休止状態）
    case z6 // FAB（押下状態）
    case z8 // メニュー、サブメニュー
    case z9 // サブメニュー（+1）
    case z12 // FAB（アクティブ）
    case z16 // ナビゲーションドロワー、モーダルボトムシート
    case z24 // ダイアログ、モーダル

    var shadow: ShadowStyle {
        switch self {
        case .z0: Shadows.none
        case .z1: Shadows.xs
        case .z2: Shadows.sm
        case .z3: Shadows.button
        case .z4: Shadows.md
        case .z6: Shadows.lg
        case .z8: Shadows.lg
        case .z9: Shadows.lg
        case .z12: Shadows.xl
        case .z16: Shadows.xxl
        case .z24: Shadows.modal
        }
    }
}
