//
//  ChatAPIClientType.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

/// Anthropic APIクライアントのプロトコル
public protocol ChatAPIClientType: Sendable {
    func sendMessage(messages: [ChatMessage], mcpContext: MCPContext?, apiKey: String) async throws -> ChatResponse
    func streamMessage(messages: [ChatMessage], mcpContext: MCPContext?, apiKey: String) async throws -> AsyncThrowingStream<String, Error>
}
