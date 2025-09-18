//
//  ServiceFactory.swift
//  Domain
//
//  Created by k_terada on 2025/01/24.
//

import Foundation
import Library
import Tools

/// ServiceFactoryの抽象基底クラス
/// DI層で具象実装を提供する
@Observable
open class ServiceFactory {
    private let _appBaseStateService = AppBaseStateServiceMock()
    /// AppBaseStateサービス
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var appBaseStateService: AppBaseStateServiceType {
        _appBaseStateService
    }

    private let _launchReasonService = LaunchReasonServiceMock()
    /// LaunchReasonサービス
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var launchReasonService: LaunchReasonServiceType {
        _launchReasonService
    }

    /// 音声認識サービス
    /// 開発時のデフォルト実装として実装を返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var speechRecognitionService: SpeechRecognitionServiceType {
        // TODO: SpeechRecognitionServiceMockはSFSpeechRecognizerAuthorizationStatusの
        // Speech framework依存を解消してから実装
        SpeechRecognitionService()
    }

    private let _speechSynthesisService = SpeechSynthesisServiceMock()
    /// 音声合成サービス
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var speechSynthesisService: SpeechSynthesisServiceType {
        _speechSynthesisService
    }

    private let _anthropicAPIService = AnthropicAPIServiceMock()
    /// Anthropic APIサービス
    /// 開発時のデフォルト実装としてMockを返す
    /// 本番環境では必ずDI層でオーバーライドすること
    open var anthropicAPIService: ChatServiceType {
        _anthropicAPIService
    }

    public init() {}
}
