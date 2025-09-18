//
//  ChatContext.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// 会話のコンテキスト
public struct ChatContext: Sendable {
    /// 会話履歴
    public let messages: [ChatMessage]

    /// MCPサーバーのコンテキスト
    public let mcpContext: MCPContext?

    public init(messages: [ChatMessage], mcpContext: MCPContext? = nil) {
        self.messages = messages
        self.mcpContext = mcpContext
    }
}
