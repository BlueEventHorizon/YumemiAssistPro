//
//  Color+Hex.swift
//  Tools
//
//  SwiftUI Color型の16進数変換拡張
//  Created by k_terada on 2025/06/10.
//  Copyright © 2025 k2moons. All rights reserved.
//

import SwiftUI

public extension Color {
    /// 16進数のInt値からColorを初期化する
    /// - Parameters:
    ///   - hex: 16進数の色値（例: 0xFF0000）
    ///   - alpha: アルファ値（0.0〜1.0、デフォルト1.0）
    init(hex: Int, alpha: Double = 1.0) {
        let red = Double((hex & 0xFF0000) >> 16) / 255.0
        let green = Double((hex & 0x00FF00) >> 8) / 255.0
        let blue = Double(hex & 0x0000FF) / 255.0
        self.init(red: red, green: green, blue: blue, opacity: alpha)
    }

    /// 16進数の文字列からColorを初期化する
    /// - Parameters:
    ///   - hex: 16進数の色値文字列（例: "FF0000", "#FF0000", "0xFF0000"）
    ///   - alpha: アルファ値（0.0〜1.0、デフォルト1.0）
    init(hex: String, alpha: Double = 1.0) {
        var tmp = hex.trimmingCharacters(in: .whitespacesAndNewlines)

        // プレフィックスを除去
        if tmp.hasPrefix("0x") || tmp.hasPrefix("0X") {
            tmp = String(tmp.dropFirst(2))
        } else if tmp.hasPrefix("#") {
            tmp = String(tmp.dropFirst())
        }

        // 有効な16進数文字列かチェック
        let hexSet = CharacterSet(charactersIn: "0123456789ABCDEFabcdef")
        guard !tmp.isEmpty,
              tmp.rangeOfCharacter(from: hexSet.inverted) == nil else {
            // 無効な文字列の場合は黒色
            self.init(red: 0, green: 0, blue: 0, opacity: min(max(alpha, 0), 1))
            return
        }

        // 長さを6文字に調整（短い場合は先頭に0を補完、長い場合は末尾を切り取り）
        if tmp.count < 6 {
            tmp = String(repeating: "0", count: 6 - tmp.count) + tmp
        } else if tmp.count > 6 {
            tmp = String(tmp.prefix(6))
        }

        // 16進数値に変換
        let value = Int(tmp, radix: 16) ?? 0
        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0

        self.init(red: red, green: green, blue: blue, opacity: min(max(alpha, 0), 1))
    }
}
