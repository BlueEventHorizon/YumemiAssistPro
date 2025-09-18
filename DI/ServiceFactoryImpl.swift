//
//  ServiceFactoryImpl.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/04.
//

import Domain
import Foundation
import Infrastructure
import Library
import Tools

/// ServiceFactoryの具象実装
public final class ServiceFactoryImpl: ServiceFactory {
    private let repositoryFactory: RepositoryFactory
    private let dataStoreFactory: DataStoreFactory

    private lazy var _appBaseStateService = AppBaseStateService(dataStore: dataStoreFactory.appBaseStateDataStore)
    override public var appBaseStateService: AppBaseStateServiceType {
        _appBaseStateService
    }

    private lazy var _launchReasonService = LaunchReasonService(dataStore: dataStoreFactory.launchReasonDataStore)
    override public var launchReasonService: LaunchReasonServiceType {
        _launchReasonService
    }

    // 音声認識サービス - 設定に基づいてプロバイダーを選択
    override public var speechRecognitionService: SpeechRecognitionServiceType {
        // 現在はAppleのみサポート
        // 将来的にはappSettingsDataStoreから設定を読んで切り替える
        // let provider = await dataStoreFactory.appSettingsDataStore.speechRecognitionProvider ?? .apple
        let provider = SpeechRecognitionProvider.default
        return SpeechFactory.createRecognitionService(provider: provider)
    }

    // 音声合成サービス - 設定に基づいてプロバイダーを選択
    override public var speechSynthesisService: SpeechSynthesisServiceType {
        // 現在はAppleのみサポート
        // 将来的にはappSettingsDataStoreから設定を読んで切り替える
        // let provider = await dataStoreFactory.appSettingsDataStore.speechSynthesisProvider ?? .apple
        let provider = SpeechSynthesisProvider.default
        return SpeechFactory.createSynthesisService(provider: provider)
    }

    // チャットサービス - 設定に基づいてプロバイダーを選択
    override public var anthropicAPIService: ChatServiceType {
        // 現在はAnthropicのみサポート
        // 将来的にはappSettingsDataStoreから設定を読んで切り替える
        // let provider = await dataStoreFactory.appSettingsDataStore.chatProvider ?? .anthropic
        let provider = ChatProvider.default
        return ChatFactory.createChatService(
            provider: provider,
            config: dataStoreFactory.appSettingsDataStore
        )
    }

    public init(dataStoreFactory: DataStoreFactory) {
        self.dataStoreFactory = dataStoreFactory
        self.repositoryFactory = RepositoryFactoryImpl()

        super.init()
    }
}
