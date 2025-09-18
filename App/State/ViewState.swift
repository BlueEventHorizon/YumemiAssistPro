//
//  ViewState.swift
//  TemplateApp
//
//  Created by k_terada on 2025/06/27.
//

enum ViewState {
    //// ビューの読み込み前
    case none

    /// データの取得中
    case loading
    case refreshing

    /// データ取得済み
    case loaded

    /// エラー
    case error
}
