# ChatLib

チャット機能の汎用ライブラリ。複数のAIプロバイダー（Anthropic、OpenAI、Gemini等）を統一的に扱うための抽象化を提供。

## 基本構成

```
ChatLib/
├── ChatProvider.swift       # プロバイダー選択enum
├── ChatFactory.swift        # プロバイダー別実装生成
├── ChatService.swift        # 統一チャットサービス
├── ChatServiceType.swift    # サービス抽象化
└── Anthropic/              # Anthropic専用実装
    ├── AnthropicAPIClient.swift
    └── ChatMessage+AnthropicAPI.swift
```

## 使用方法

### DI層での統合

```swift
// DI/ServiceFactory.swift
import ChatLib

override public var chatService: ChatServiceType {
    // 設定に基づいてプロバイダーを選択
    let provider = ChatProvider.default  // または設定から取得
    return ChatFactory.createChatService(
        provider: provider,
        config: dataStoreFactory.appSettingsDataStore
    )
}
```

### Domain層での利用

```swift
// Domain層ではChatServiceTypeプロトコルのみ依存
import ChatLib

public actor BusinessService {
    private let chatService: ChatServiceType
    
    public init(chatService: ChatServiceType) {
        self.chatService = chatService
    }
    
    public func processQuery(_ query: String) async throws -> String {
        let response = try await chatService.sendMessage(query, context: nil)
        return response.content
    }
}
```

## 新プロバイダーの追加

1. `ChatProvider.swift` にenum case追加
2. `ChatFactory.swift` にswitch case追加  
3. 新APIクライアント実装（`XXXAPIClient: ChatAPIClientType`）
4. 必要に応じてメッセージ変換拡張作成

## 設計原則

- **プロバイダー非依存**: Domain層は特定のAIプロバイダーを知らない
- **Factory注入**: DI層でプロバイダー選択、Domain層で抽象的に利用
- **設定駆動**: 実行時のプロバイダー切り替え可能
- **MCP対応**: Model Context Protocol統合済み