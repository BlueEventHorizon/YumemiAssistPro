//
//  ChatServiceType.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// Anthropic APIサービスのプロトコル
public protocol ChatServiceType: Sendable {
    /// メッセージを送信して応答を取得
    func sendMessage(_ message: String, context: ChatContext?) async throws -> ChatResponse

    /// メッセージをストリーミングで送信
    func streamMessage(_ message: String, context: ChatContext?) async throws -> AsyncThrowingStream<String, Error>

    /// 会話コンテキストをリセット
    func resetContext() async

    /// APIキーの設定状態を確認
    func isAPIKeyConfigured() async -> Bool

    /// APIキーを取得（マスク済み）
    func getMaskedAPIKey() async -> String

    /// 設定情報を更新
    func updateConfig(_ newConfig: ChatConfigType) async
}
