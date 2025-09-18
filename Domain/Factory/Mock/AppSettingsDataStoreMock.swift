//
//  AppSettingsDataStoreMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Library
import Tools

/// AppSettingsDataStoreのMock実装
public actor AppSettingsDataStoreMock: AppSettingsDataStoreType {
    private var _anthropicAPIKey: String?
    private var _mcpServerURL: String?
    private var _mcpServerName: String?
    private var _mcpAuthToken: String?
    private var _speechRate: Float = SpeechConstants.defaultSpeechRate
    private var _systemPrompt: String? = "モック用システムプロンプト"

    public init() {}

    // AppSettingsDataStoreType適合
    public var anthropicAPIKey: String? {
        get async { _anthropicAPIKey }
    }

    public var mcpServerURL: String? {
        get async { _mcpServerURL }
    }

    public var mcpServerName: String? {
        get async { _mcpServerName }
    }

    public var mcpAuthToken: String? {
        get async { _mcpAuthToken }
    }

    public var speechRate: Float {
        get async { _speechRate }
    }

    public var systemPrompt: String? {
        get async { _systemPrompt }
    }

    // AnthropicAPIConfigType適合
    public var apiKey: String {
        get async { _anthropicAPIKey ?? "" }
    }

    public func updateAPIKey(_ apiKey: String?) async throws {
        _anthropicAPIKey = apiKey
    }

    public func updateMCPSettings(serverURL: String?, serverName: String?, authToken: String?) async throws {
        _mcpServerURL = serverURL
        _mcpServerName = serverName
        _mcpAuthToken = authToken
    }

    public func updateSpeechRate(_ rate: Float) async throws {
        _speechRate = rate
    }

    public func updateSystemPrompt(_ prompt: String) async throws {
        _systemPrompt = prompt
    }

    public func clearSettings() async throws {
        _anthropicAPIKey = nil
        _mcpServerURL = nil
        _mcpServerName = nil
        _mcpAuthToken = nil
        _speechRate = SpeechConstants.defaultSpeechRate
        _systemPrompt = "モック用システムプロンプト"
    }

    public func settingsChangeStream() async -> AsyncStream<String> {
        AsyncStream { _ in }
    }
}
