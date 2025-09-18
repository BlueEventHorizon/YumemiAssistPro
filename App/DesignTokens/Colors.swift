//
//  Colors.swift
//  BWContactBook
//
//  デザイントークン - カラーパレット定義
//  Created by k_terada on 2025/01/26.
//

import SwiftUI

public enum Colors {
    // MARK: - Primary Palette (グリーン系)

    public static let primary50 = Color(#colorLiteral(red: 0.941, green: 0.992, blue: 0.957, alpha: 1)) // #F0FDF4 最も薄い緑
    public static let primary100 = Color(#colorLiteral(red: 0.863, green: 0.988, blue: 0.906, alpha: 1)) // #DCFCE7 薄い緑（無効状態）
    public static let primary200 = Color(#colorLiteral(red: 0.733, green: 0.969, blue: 0.816, alpha: 1)) // #BBF7D0 無効ボタンの背景
    public static let primary300 = Color(#colorLiteral(red: 0.525, green: 0.937, blue: 0.675, alpha: 1)) // #86EFAC
    public static let primary400 = Color(#colorLiteral(red: 0.290, green: 0.871, blue: 0.502, alpha: 1)) // #4ADE80
    public static let primary500 = Color(#colorLiteral(red: 0.063, green: 0.725, blue: 0.506, alpha: 1)) // #10B981 メイングリーン（CTAボタン）
    public static let primary600 = Color(#colorLiteral(red: 0.020, green: 0.588, blue: 0.412, alpha: 1)) // #059669
    public static let primary700 = Color(#colorLiteral(red: 0.016, green: 0.471, blue: 0.341, alpha: 1)) // #047857
    public static let primary800 = Color(#colorLiteral(red: 0.020, green: 0.373, blue: 0.275, alpha: 1)) // #065F46
    public static let primary900 = Color(#colorLiteral(red: 0.016, green: 0.306, blue: 0.231, alpha: 1)) // #064E3B 最も濃い緑

    // MARK: - Secondary Palette (ティール/ネイビー系)

    public static let secondary50 = Color(#colorLiteral(red: 0.980, green: 0.980, blue: 0.976, alpha: 1)) // #FAFAF9 最も薄いウォームグレー
    public static let secondary100 = Color(#colorLiteral(red: 0.961, green: 0.961, blue: 0.957, alpha: 1)) // #F5F5F4
    public static let secondary200 = Color(#colorLiteral(red: 0.906, green: 0.898, blue: 0.894, alpha: 1)) // #E7E5E4
    public static let secondary300 = Color(#colorLiteral(red: 0.839, green: 0.827, blue: 0.820, alpha: 1)) // #D6D3D1
    public static let secondary400 = Color(#colorLiteral(red: 0.659, green: 0.635, blue: 0.620, alpha: 1)) // #A8A29E
    public static let secondary500 = Color(#colorLiteral(red: 0.471, green: 0.443, blue: 0.424, alpha: 1)) // #78716C 基調ウォームグレー
    public static let secondary600 = Color(#colorLiteral(red: 0.341, green: 0.325, blue: 0.306, alpha: 1)) // #57534E ボタン/クローム
    public static let secondary700 = Color(#colorLiteral(red: 0.267, green: 0.251, blue: 0.235, alpha: 1)) // #44403C ナビ/バー（濃）
    public static let secondary800 = Color(#colorLiteral(red: 0.161, green: 0.145, blue: 0.141, alpha: 1)) // #292524 ダーク背景
    public static let secondary900 = Color(#colorLiteral(red: 0.110, green: 0.098, blue: 0.090, alpha: 1)) // #1C1917 最も濃いウォームグレー

    // MARK: - Accent Orange Palette (アクセント: オレンジ系)

    public static let accentOrange50 = Color(#colorLiteral(red: 1.000, green: 0.953, blue: 0.914, alpha: 1)) // #FFF3E9 最も薄いオレンジ（選択背景など）
    public static let accentOrange100 = Color(#colorLiteral(red: 1.000, green: 0.906, blue: 0.816, alpha: 1)) // #FFE7D0
    public static let accentOrange200 = Color(#colorLiteral(red: 0.992, green: 0.804, blue: 0.631, alpha: 1)) // #FDCDA1
    public static let accentOrange300 = Color(#colorLiteral(red: 0.984, green: 0.682, blue: 0.427, alpha: 1)) // #FBAE6D
    public static let accentOrange400 = Color(#colorLiteral(red: 0.976, green: 0.576, blue: 0.278, alpha: 1)) // #F99347
    public static let accentOrange500 = Color(#colorLiteral(red: 0.969, green: 0.471, blue: 0.129, alpha: 1)) // #F77821 アクセントオレンジ（選択色・強調）
    public static let accentOrange600 = Color(#colorLiteral(red: 0.871, green: 0.384, blue: 0.090, alpha: 1)) // #DE6217
    public static let accentOrange700 = Color(#colorLiteral(red: 0.737, green: 0.306, blue: 0.067, alpha: 1)) // #BC4E11
    public static let accentOrange800 = Color(#colorLiteral(red: 0.588, green: 0.235, blue: 0.051, alpha: 1)) // #963C0D
    public static let accentOrange900 = Color(#colorLiteral(red: 0.478, green: 0.184, blue: 0.039, alpha: 1)) // #7A2F0A

    // MARK: - Accent Coral Palette (アクセント: コーラル)

    public static let accentCoral500 = Color(#colorLiteral(red: 0.949, green: 0.471, blue: 0.369, alpha: 1)) // #F2785E

    // MARK: - Utility Palettes (ステータス系)

    public static let warningAmber500 = Color(#colorLiteral(red: 0.9529411793, green: 0.6862745285, blue: 0.1333333403, alpha: 1)) // #F59E0B
    public static let errorRed500 = Color(#colorLiteral(red: 0.937, green: 0.267, blue: 0.267, alpha: 1)) // #EF4444
    public static let infoBlue500 = Color(#colorLiteral(red: 0.231, green: 0.510, blue: 0.965, alpha: 1)) // #3B82F6

    // MARK: - Neutral Palette (グレー系)

    public static let neutral0 = Color.white
    public static let neutral50 = Color(#colorLiteral(red: 0.976, green: 0.980, blue: 0.984, alpha: 1)) // #F9FAFB 最も薄いグレー
    public static let neutral075 = Color(#colorLiteral(red: 0.980, green: 0.984, blue: 0.988, alpha: 1)) // #FAFBFC
    public static let neutral100 = Color(#colorLiteral(red: 0.961, green: 0.969, blue: 0.980, alpha: 1)) // #F5F7FA アプリ背景
    public static let neutral200 = Color(#colorLiteral(red: 0.910, green: 0.925, blue: 0.941, alpha: 1)) // #E8ECF0 カード背景
    public static let neutral225 = Color(#colorLiteral(red: 0.898, green: 0.910, blue: 0.922, alpha: 1)) // #E5E8EB
    public static let neutral300 = Color(#colorLiteral(red: 0.820, green: 0.851, blue: 0.878, alpha: 1)) // #D1D9E0
    public static let neutral350 = Color(#colorLiteral(red: 0.820, green: 0.835, blue: 0.859, alpha: 1)) // #D1D5DB
    public static let neutral400 = Color(#colorLiteral(red: 0.722, green: 0.761, blue: 0.800, alpha: 1)) // #B8C2CC
    public static let neutral500 = Color(#colorLiteral(red: 0.529, green: 0.584, blue: 0.631, alpha: 1)) // #8795A1
    public static let neutral600 = Color(#colorLiteral(red: 0.420, green: 0.451, blue: 0.502, alpha: 1)) // #6B7280 セカンダリテキスト
    public static let neutral650 = Color(#colorLiteral(red: 0.451, green: 0.506, blue: 0.553, alpha: 1)) // #73818D
    public static let neutral700 = Color(#colorLiteral(red: 0.290, green: 0.333, blue: 0.408, alpha: 1)) // #4A5568
    public static let neutral800 = Color(#colorLiteral(red: 0.176, green: 0.212, blue: 0.282, alpha: 1)) // #2D3748
    public static let neutral850 = Color(#colorLiteral(red: 0.118, green: 0.141, blue: 0.161, alpha: 1)) // #1E2429
    public static let neutral900 = Color(#colorLiteral(red: 0.102, green: 0.102, blue: 0.102, alpha: 1)) // #1A1A1A プライマリテキスト
    public static let neutral1000 = Color.black
}
