//
//  AppBaseState.swift
//  TemplateApp
//
//  Created by k_terada on 2025/06/27.
//

import Foundation

/// アプリケーションの基底状態を表すenum
public enum AppBaseState: Sendable, CaseIterable, Equatable {
    case splash // スプラッシュ画面
    case maintenance // サーバメンテナンス画面
    case forcedUpdate // 強制アップデート画面
    case networkFatalError // 致命的ネットワークエラー（リトライ不要）
    case signup // サインアップ
    case signIn // サインイン
    case feature // 通常画面
    case debug // デバッグ画面

    /// 状態名を取得
    public var name: String {
        switch self {
        case .splash: "splash"
        case .maintenance: "maintenance"
        case .forcedUpdate: "forcedUpdate"
        case .networkFatalError: "networkFatalError"
        case .signup: "signup"
        case .signIn: "signIn"
        case .feature: "feature"
        case .debug: "debug"
        }
    }
}
