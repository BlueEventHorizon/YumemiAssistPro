//
//  ChatMessage.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// 会話メッセージ
public struct ChatMessage: Sendable {
    public enum Role: Sendable {
        case user
        case assistant
    }

    public let role: Role
    public let content: String
    public let timestamp: Date

    public init(role: Role, content: String, timestamp: Date = Date()) {
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}
