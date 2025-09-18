//
//  LoadingViewModifier.swift
//  TemplateApp
//
//  Created by k_terada on 2025/06/27.
//

import SwiftUI

// MARK: - LoadingViewModifier

/// ローディング画面を表示するViewModifier
/// 外部から任意のローディングViewを渡すことで、個別の制御が可能
/// - Parameters:
///   - view: 表示するローディング画面
///   - isTapDisabled: ローディング中のタップ無効化フラグ
struct LoadingViewModifier<LoadingView: View>: ViewModifier {
    var view: LoadingView
    var isTapDisabled: Bool

    func body(content: Content) -> some View {
        content
            .allowsHitTesting(!isTapDisabled) // タップ無効化制御
            .overlay(AnyView(view)) // ローディング画面を重ね合わせ
    }
}

// MARK: - Extension View

extension View {
    /// ローディング画面を表示するViewModifierを適用
    /// - Parameters:
    ///   - view: 表示するローディング画面（任意のViewを渡すことで個別制御が可能）
    ///   - isTapDisabled: ローディング中のタップ無効化フラグ（デフォルト: false）
    /// - Returns: LoadingViewModifierが適用されたView
    func loading(view: some View, isTapDisabled: Bool = false) -> some View {
        modifier(LoadingViewModifier(view: view, isTapDisabled: isTapDisabled))
    }
}

// MARK: - Preview

private struct SampleButtonX: View {
    @State private var tappedText: String = ""

    var body: some View {
        VStack(spacing: 40) {
            Button("Tap Me") {
                tappedText = "Button was tapped"
            }

            Text(tappedText)

            Spacer()
        }
        .padding()
    }
}

/// プレビュー用サンプルローディングView
/// ローディング画面の実装例
private struct SampleLoadingView: View {
    var body: some View {
        VStack {
            ProgressView("BUSY")
                .scaleEffect(1.5)
        }
        .padding()
        .background(Color.white.opacity(0.8))
        .cornerRadius(10)
    }
}

#Preview("タップ不可") {
    SampleButtonX()
        .loading(view: SampleLoadingView(), isTapDisabled: true)
}

#Preview("タップ可") {
    SampleButtonX()
        .loading(view: SampleLoadingView(), isTapDisabled: false)
}
