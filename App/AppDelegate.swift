//
//  AppDelegate.swift
//  TemplateApp
//
//  Created by k_terada on 2025/06/27.
//

import DI
import Domain
import Tools
import UIKit

public final class AppDelegate: UIResponder, UIApplicationDelegate {
    let dataStoreFactory: DataStoreFactory = DataStoreFactoryImpl()
    public lazy var serviceFactory: ServiceFactory = ServiceFactoryImpl(dataStoreFactory: dataStoreFactory)

    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        configure()
        return true
    }

    public func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // pushNotification.setDeviceToken(deviceToken)
    }

    public func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        logger.error("リモート通知の登録に失敗しました: \(error.localizedDescription)")
    }

    /// アピアランス等を設定する
    private func configure() {
        // TODO:
    }
}
