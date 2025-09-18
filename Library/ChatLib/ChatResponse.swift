//
//  ChatResponse.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// Anthropic APIの応答
public struct ChatResponse: Sendable {
    /// 生成されたテキスト
    public let text: String

    /// 使用されたトークン数
    public let tokenCount: Int

    public init(text: String, tokenCount: Int) {
        self.text = text
        self.tokenCount = tokenCount
    }
}
