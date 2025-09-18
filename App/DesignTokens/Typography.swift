//
//  Typography.swift
//  BWContactBook
//
//  デザイントークン - タイポグラフィシステム
//  Created by k_terada on 2025/08/26.
//

import SwiftUI

/// タイポグラフィシステム定義
public enum Typography {
    // MARK: - Display (最大サイズのテキスト)

    public static let displayLarge = Font.system(size: 48, weight: .bold, design: .rounded)
    public static let displayMedium = Font.system(size: 40, weight: .bold, design: .rounded)
    public static let displaySmall = Font.system(size: 36, weight: .semibold, design: .rounded)

    // MARK: - Heading (見出し)

    public static let heading1 = Font.system(size: 32, weight: .bold, design: .rounded)
    public static let heading2 = Font.system(size: 28, weight: .bold, design: .rounded)
    public static let heading3 = Font.system(size: 24, weight: .semibold, design: .rounded)
    public static let heading4 = Font.system(size: 20, weight: .semibold, design: .rounded)
    public static let heading5 = Font.system(size: 18, weight: .semibold, design: .rounded)
    public static let heading6 = Font.system(size: 16, weight: .semibold, design: .rounded)

    // MARK: - Title (タイトル)

    public static let titleLarge = Font.system(size: 22, weight: .medium, design: .default)
    public static let titleMedium = Font.system(size: 18, weight: .medium, design: .default)
    public static let titleSmall = Font.system(size: 16, weight: .medium, design: .default)

    // MARK: - Body (本文)

    public static let bodyLarge = Font.system(size: 17, weight: .regular, design: .default)
    public static let bodyMedium = Font.system(size: 15, weight: .regular, design: .default)
    public static let bodySmall = Font.system(size: 13, weight: .regular, design: .default)

    public static let bodyLargeBold = Font.system(size: 17, weight: .semibold, design: .default)
    public static let bodyMediumBold = Font.system(size: 15, weight: .semibold, design: .default)
    public static let bodySmallBold = Font.system(size: 13, weight: .semibold, design: .default)

    // MARK: - Label (ラベル)

    public static let labelLarge = Font.system(size: 14, weight: .medium, design: .default)
    public static let labelMedium = Font.system(size: 12, weight: .medium, design: .default)
    public static let labelSmall = Font.system(size: 11, weight: .medium, design: .default)

    // MARK: - Caption (キャプション)

    public static let captionLarge = Font.system(size: 12, weight: .regular, design: .default)
    public static let captionMedium = Font.system(size: 11, weight: .regular, design: .default)
    public static let captionSmall = Font.system(size: 10, weight: .regular, design: .default)

    public static let captionBold = Font.system(size: 12, weight: .semibold, design: .default)

    // MARK: - Button (ボタン)

    public static let buttonLarge = Font.system(size: 18, weight: .semibold, design: .rounded)
    public static let buttonMedium = Font.system(size: 16, weight: .semibold, design: .rounded)
    public static let buttonSmall = Font.system(size: 14, weight: .semibold, design: .rounded)

    // MARK: - Navigation (ナビゲーション)

    public static let navigationTitle = Font.system(size: 17, weight: .semibold, design: .default)
    public static let navigationSubtitle = Font.system(size: 13, weight: .regular, design: .default)
    public static let tabLabel = Font.system(size: 10, weight: .medium, design: .default)

    // MARK: - Special (特殊用途)

    /// 数値表示用（等幅フォント）
    public static let numberLarge = Font.system(size: 24, weight: .medium, design: .monospaced)
    public static let numberMedium = Font.system(size: 18, weight: .medium, design: .monospaced)
    public static let numberSmall = Font.system(size: 14, weight: .medium, design: .monospaced)

    /// コード表示用
    public static let code = Font.system(size: 13, weight: .regular, design: .monospaced)
    public static let codeBold = Font.system(size: 13, weight: .semibold, design: .monospaced)

    // MARK: - Line Height (行間)

    public enum LineHeight {
        public static let tight: CGFloat = 1.2
        public static let normal: CGFloat = 1.5
        public static let relaxed: CGFloat = 1.75
        public static let loose: CGFloat = 2.0
    }

    // MARK: - Letter Spacing (文字間隔)

    public enum LetterSpacing {
        public static let tighter: CGFloat = -0.05
        public static let tight: CGFloat = -0.025
        public static let normal: CGFloat = 0
        public static let wide: CGFloat = 0.025
        public static let wider: CGFloat = 0.05
        public static let widest: CGFloat = 0.1
    }

    // MARK: - Text Alignment

    public enum TextAlignment {
        case leading
        case center
        case trailing
        case justified

        var alignment: SwiftUI.TextAlignment {
            switch self {
            case .leading: .leading
            case .center: .center
            case .trailing: .trailing
            case .justified: .leading // SwiftUIではjustifiedは直接サポートされていない
            }
        }
    }

    // MARK: - Font Weight Extension

    public enum FontWeight {
        case thin
        case ultraLight
        case light
        case regular
        case medium
        case semibold
        case bold
        case heavy
        case black

        var weight: Font.Weight {
            switch self {
            case .thin: .thin
            case .ultraLight: .ultraLight
            case .light: .light
            case .regular: .regular
            case .medium: .medium
            case .semibold: .semibold
            case .bold: .bold
            case .heavy: .heavy
            case .black: .black
            }
        }
    }
}
