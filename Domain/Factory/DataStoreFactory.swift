//
//  DataStoreFactory.swift
//  Domain
//
//  Created by k_terada on 2025/01/24.
//

import Foundation
import Tools

/// DataStoreFactoryの抽象基底クラス
/// DI層で具象実装を提供する
@Observable
open class DataStoreFactory {
    private let _launchReasonDataStore = LaunchReasonDataStoreMock()
    /// LaunchReasonデータストア
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var launchReasonDataStore: LaunchReasonDataStoreType {
        _launchReasonDataStore
    }

    private let _appBaseStateDataStore = AppBaseStateDataStoreMock()
    /// AppBaseStateデータストア
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var appBaseStateDataStore: AppBaseStateDataStoreType {
        _appBaseStateDataStore
    }

    private let _appSettingsDataStore = AppSettingsDataStoreMock()
    /// 設定データストア
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var appSettingsDataStore: AppSettingsDataStoreType {
        _appSettingsDataStore
    }

    public init() {}
}
