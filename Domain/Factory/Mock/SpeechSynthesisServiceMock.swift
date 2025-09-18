//
//  SpeechSynthesisServiceMock.swift
//  Domain
//
//  Created by k_terada on 2025/08/08.
//

import Foundation
import Library
import Tools

/// SpeechSynthesisServiceのMock実装
public actor SpeechSynthesisServiceMock: SpeechSynthesisServiceType {
    public func speak(_ text: String, rate: Float) async throws {}

    public func speak(_ text: String) async throws {}

    public func stopSpeaking() async {}

    public func isSpeaking() async -> Bool {
        false
    }

    public func synthesisStateStream() async -> AsyncStream<SpeechSynthesisState> {
        AsyncStream { _ in }
    }

    public init() {}
}
