//
//  DataStoreFactoryImpl.swift
//  DI
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import Foundation
import Infrastructure
import Tools

/// DataStoreFactoryの具象実装
public final class DataStoreFactoryImpl: DataStoreFactory {
    private lazy var _launchReasonDataStore = LaunchReasonDataStoreImpl()
    override public var launchReasonDataStore: LaunchReasonDataStoreType {
        _launchReasonDataStore
    }

    private lazy var _appBaseStateDataStore = AppBaseStateDataStoreImpl()
    override public var appBaseStateDataStore: AppBaseStateDataStoreType {
        _appBaseStateDataStore
    }

    // 設定DataStore
    private let _appSettingsDataStore = AppSettingsDataStoreImpl()
    override public var appSettingsDataStore: AppSettingsDataStoreType {
        _appSettingsDataStore
    }

    override public init() {
        super.init()
    }
}
