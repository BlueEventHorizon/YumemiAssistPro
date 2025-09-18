//
//  BaseView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import Foundation
import SwiftUI
import Tools

public struct BaseView: View {
    @State var viewModel: BaseViewModel?
    @Environment(DataStoreFactory.self) private var dataStoreFactory

    public var body: some View {
        ZStack {
            // 背景色を設定
            Theme.Surface.background
                .ignoresSafeArea()

            switch viewModel?.state {
            case .splash:
                SplashView()

            case .feature:
                FeatureView()

            case .signup:
                SignupView()

            case .forcedUpdates:
                ForceUpdateView()

            case let .maintenance(error):
                MaintenanceView(domainError: error)

            case let .networkError(error):
                NetworkErrorView(domainError: error)

            case nil:
                SplashView()
            }
        }
        .preferredColorScheme(viewModel?.isDarkMode == true ? .dark : .light)
        .onAppear {
            if viewModel == nil {
                viewModel = BaseViewModel(dataStoreFactory: dataStoreFactory)
            }
        }
        .debugMenu()
    }
}

@MainActor
@Observable
final class BaseViewModel {
    var state: BaseViewState = .feature
    var isDarkMode: Bool = false

    /// エラーメッセージ（エラーが発生した場合に設定）
    private(set) var errorMessage: String?

    /// AsyncStreamのTaskを管理するためのコレクション
    private var tasks = Set<Task<Void, Never>>()

    // MARK: - Initializer

    /// BaseViewModelの初期化
    /// - Parameter dataStoreFactory: DataStoreのFactory（デフォルトは共有インスタンス）
    init(dataStoreFactory: DataStoreFactory) {
        logger.trace("\(#function)")

        configureSubscription(dataStore: dataStoreFactory.launchReasonDataStore)
    }

    func stop() {
        logger.trace("\(#function)")

        Task {
            // AsyncStreamのTaskをキャンセル
            tasks.forEach { $0.cancel() }
        }
    }

    deinit {}

    // MARK: - Public Methods

    /// エラーメッセージをクリアする
    func clearError() {
        errorMessage = nil
    }

    // MARK: - Private Methods

    /// AsyncStreamでDataStoreとの接続を設定
    private func configureSubscription(dataStore: LaunchReasonDataStoreType) {
        // 既存のタスクをキャンセル
        tasks.forEach { $0.cancel() }
        tasks.removeAll()

        // LaunchReasonDataStoreからのAsyncStream購読
        let launchTask = Task { @MainActor in
            for await event in await dataStore.eventStream() {
                logger.debug("LaunchReasonEvent received: \(event.description)")
                // ここでUI操作やビジネスロジックを実行
                // 例: 画面遷移、アラート表示、ログ出力など
            }
        }
        tasks.insert(launchTask)
    }
}
