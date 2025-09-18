//
//  MainView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/05/22.
//

import Domain
import SwiftUI
import Tools

@main
struct MainView: App {
    @UIApplicationDelegateAdaptor var appDelegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            VStack {
                BaseView()
            }
            .environment(appDelegate.serviceFactory)
            .environment(appDelegate.dataStoreFactory)
        }
    }
}
