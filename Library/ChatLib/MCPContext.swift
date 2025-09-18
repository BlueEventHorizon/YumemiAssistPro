//
//  MCPContext.swift
//  YumemiAssistPro
//
//  Created by k_terada on 2025/08/09.
//

import Foundation

/// MCPコンテキスト
public struct MCPContext: Sendable {
    /// MCPサーバーのURL
    public let serverURL: String?

    /// トランスポートタイプ
    public let transportType: String?

    /// その他のMCP関連パラメータ
    public let parameters: [String: String]

    public init(serverURL: String? = nil, transportType: String? = nil, parameters: [String: String] = [:]) {
        self.serverURL = serverURL
        self.transportType = transportType
        self.parameters = parameters
    }
}
