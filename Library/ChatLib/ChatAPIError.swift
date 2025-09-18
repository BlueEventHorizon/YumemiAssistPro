//
//  ChatAPIError.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// Anthropic APIのエラー
public enum ChatAPIError: LocalizedError {
    case apiKeyNotConfigured
    case invalidRequest(String)
    case networkError(String)
    case rateLimitExceeded
    case serverError(String)
    case mcpConnectionError(String)

    public var errorDescription: String? {
        switch self {
        case .apiKeyNotConfigured:
            "APIキーが設定されていません"
        case let .invalidRequest(message):
            "無効なリクエスト: \(message)"
        case let .networkError(message):
            "ネットワークエラー: \(message)"
        case .rateLimitExceeded:
            "APIのレート制限に達しました"
        case let .serverError(message):
            "サーバーエラー: \(message)"
        case let .mcpConnectionError(message):
            "MCP接続エラー: \(message)"
        }
    }
}
