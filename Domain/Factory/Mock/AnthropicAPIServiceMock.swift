//
//  AnthropicAPIServiceMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Library
import Tools

/// AnthropicAPIServiceのMock実装
public actor AnthropicAPIServiceMock: ChatServiceType {
    public func sendMessage(_ message: String, context: ChatContext?) async throws -> ChatResponse {
        // MCPコンテキストがある場合は、それを考慮したレスポンスを返す
        var responseText = "モックレスポンス"
        if let mcpContext = context?.mcpContext, !mcpContext.parameters.isEmpty {
            responseText += "（MCPコンテキスト使用: \(mcpContext.parameters.keys.joined(separator: ", "))）"
        }

        return ChatResponse(
            text: responseText,
            tokenCount: 10
        )
    }

    public func streamMessage(_ message: String, context: ChatContext?) async throws -> AsyncThrowingStream<String, Error> {
        // モックストリーミングレスポンス
        AsyncThrowingStream { continuation in
            Task {
                let words = ["これは", "モック", "ストリーミング", "レスポンス", "です。"]
                for word in words {
                    continuation.yield(word)
                    try? await Task.sleep(nanoseconds: 200_000_000) // 0.2秒待機
                }
                continuation.finish()
            }
        }
    }

    public func resetContext() async {}

    public func isAPIKeyConfigured() async -> Bool {
        true
    }

    public func getMaskedAPIKey() async -> String {
        "sk-a...mock"
    }

    public func updateConfig(_ newConfig: ChatConfigType) async {
        // Mock実装では何もしない
    }

    public init() {}
}
