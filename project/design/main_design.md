# YumemiAssistPro 設計書

## 1. アーキテクチャ概要

### 1.1 全体構成
本アプリケーションは、Clean Architectureに基づいた層構造を採用しています。

```
┌─────────────────────────────────────────────────┐
│                  App Layer                      │
│  (SwiftUI Views, ViewModels)                   │
└────────────────────┬───────────────────────────┘
                     │
┌────────────────────▼───────────────────────────┐
│                Domain Layer                     │
│  (Services, Repository Protocols, Entities)    │
└────────────────────┬───────────────────────────┘
                     │
┌────────────────────▼───────────────────────────┐
│            Infrastructure Layer                 │
│  (API Clients, DataStore, External SDKs)      │
└────────────────────────────────────────────────┘
                     ▲
┌────────────────────┴───────────────────────────┐
│                  DI Layer                       │
│  (ServiceFactory, DataStoreFactory)           │
└────────────────────────────────────────────────┘
```

### 1.2 各層の責務

#### App層
- **責務**: UI表示とユーザーインタラクション
- **コンポーネント**:
  - View: SwiftUIビュー
  - ViewModel: @MainActor @Observable なプレゼンテーションロジック
  - Component: 再利用可能なUIコンポーネント

#### Domain層
- **責務**: ビジネスロジックとビジネスルール
- **コンポーネント**:
  - Service (Actor): ビジネスロジックの実装
  - Repository Protocol: データアクセスの抽象化
  - Entity/ValueObject: ビジネスデータモデル
  - Enum: ドメイン固有の列挙型

#### Infrastructure層
- **責務**: 外部システムとの具体的な統合
- **コンポーネント**:
  - APIClient: HTTP通信の実装
  - DataStore: データ永続化の実装
  - External SDK Wrapper: 外部ライブラリのラッパー

#### DI層
- **責務**: 依存性注入とインスタンス管理
- **コンポーネント**:
  - ServiceFactory: Serviceインスタンスの生成と管理
  - DataStoreFactory: DataStoreインスタンスの生成と管理

## 2. 音声アシスタント機能の設計

### 2.1 機能概要
音声入力 → 音声認識 → AI処理（Anthropic API + MCP） → 音声合成 → 音声出力

### 2.2 主要コンポーネント

#### 2.2.1 音声認識・音声合成（実装済み）
- `SpeechRecognitionService`: 音声→テキスト変換
- `SpeechSynthesisService`: テキスト→音声変換

#### 2.2.2 AI処理（実装中）
- `AnthropicAPIService`: Anthropic Claude APIとの通信管理
- `MCPConnectionService`: MCPサーバーとの接続管理

## 3. Anthropic API連携設計

### 3.1 レイヤー間の関係

```
┌─────────────────────────────────────────┐
│            App Layer                    │
│                                         │
│  ChatViewModel                  │
│  - ユーザー入力の受付                  │
│  - 応答の表示                          │
└────────────────┬───────────────────────┘
                 │
┌────────────────▼───────────────────────┐
│           Domain Layer                  │
│                                         │
│  AnthropicAPIService (Actor)           │
│  - 会話履歴の管理                      │
│  - コンテキストの準備                  │
│  - APIクライアントの調整               │
│                                         │
│  依存: AnthropicAPIClientType          │
│        MCPConnectorType                 │
└────────────────┬───────────────────────┘
                 │ Protocol
┌────────────────▼───────────────────────┐
│       Infrastructure Layer              │
│                                         │
│  AnthropicAPIClient                    │
│  - HTTPリクエスト/レスポンス           │
│  - JSONシリアライゼーション            │
│  - エラーハンドリング                  │
└─────────────────────────────────────────┘
```

### 3.2 データフロー

1. **ユーザー入力**
   ```
   ユーザー音声 → SpeechRecognitionService → テキスト
   ```

2. **AI処理**
   ```
   テキスト → AnthropicAPIService → AnthropicAPIClient → Anthropic API
   ```

3. **応答出力**
   ```
   AI応答 → SpeechSynthesisService → 音声出力
   ```

### 3.3 AnthropicAPIService の詳細設計

#### 責務
1. 会話履歴の管理（メモリ内）
2. MCPコンテキストの統合
3. APIリクエストの調整
4. エラーハンドリングとリトライ

#### 主要メソッド
```swift
public protocol AnthropicAPIServiceType: Sendable {
    // メッセージ送信
    func sendMessage(_ message: String, context: ChatContext?) async throws -> AnthropicResponse
    
    // コンテキストリセット
    func resetContext() async
    
    // APIキー確認
    func isAPIKeyConfigured() async -> Bool
}
```

### 3.4 AnthropicAPIClient の詳細設計

#### 責務
1. HTTPリクエストの構築
2. APIキー、ヘッダーの設定
3. レスポンスのパース
4. HTTPエラーのハンドリング

#### 実装詳細
- エンドポイント: `https://api.anthropic.com/v1/messages`
- 認証: `x-api-key` ヘッダー
- モデル: `claude-3-opus-20240229`

## 4. MCP（Model Context Protocol）連携設計

### 4.1 MCP-Swift-SDKの統合

```
┌─────────────────────────────────────────┐
│            Domain Layer                 │
│                                         │
│  MCPConnectionService (Actor)           │
│  - 接続管理                            │
│  - ツール実行の調整                    │
│  - コンテキスト取得                    │
│                                         │
│  依存: MCPConnectorType                 │
└────────────────┬───────────────────────┘
                 │ Protocol
┌────────────────▼───────────────────────┐
│       Infrastructure Layer              │
│                                         │
│  MCPConnector                          │
│  - MCP-Swift-SDKのラッパー            │
│  - サーバー接続の実装                  │
│  - ツール実行の実装                    │
│                                         │
│  依存: MCP-Swift-SDK                   │
└────────────────┬───────────────────────┘
                 │
┌────────────────▼───────────────────────┐
│         MCP-Swift-SDK                   │
│  (External Library)                     │
└─────────────────────────────────────────┘
```

### 4.2 MCPConnectorの設計

#### 責務
1. MCP-Swift-SDKの初期化とライフサイクル管理
2. サーバー接続の確立と維持
3. ツール実行のブリッジ
4. エラーハンドリング

#### 主要メソッド
```swift
public protocol MCPConnectorType: Sendable {
    // コンテキスト取得
    func fetchContext(_ context: MCPContext) async throws -> [String: String]
    
    // 接続管理
    func connect() async throws
    func disconnect() async
    
    // ツール実行
    func executeTool(_ toolName: String, parameters: [String: String]) async throws -> MCPToolResult
}
```

### 4.3 MCP-Swift-SDK統合の課題

1. **SDK仕様の確認が必要**
   - 正確なクラス名、メソッド名
   - 非同期処理の実装方法
   - エラー型の定義

2. **接続管理**
   - いつ接続を確立するか
   - 接続の再利用
   - タイムアウト処理

3. **データ変換**
   - SDK型 ↔ ドメイン型の変換
   - エラーのマッピング

## 5. データフロー全体像

```
1. 音声入力
   ↓
2. SpeechRecognitionService（音声→テキスト）
   ↓
3. ChatViewModel（UI制御）
   ↓
4. AnthropicAPIService（ビジネスロジック）
   ├─→ MCPConnectionService（コンテキスト取得）
   │    └─→ MCPConnector → MCP-Swift-SDK
   ↓
5. AnthropicAPIClient（API通信）
   ↓
6. Anthropic Claude API
   ↓
7. レスポンス処理
   ↓
8. SpeechSynthesisService（テキスト→音声）
   ↓
9. 音声出力
```

## 6. エラーハンドリング戦略

### 6.1 エラーの種類と対処

| エラー種別 | 発生箇所 | 対処方法 |
|-----------|---------|----------|
| 音声認識エラー | SpeechRecognitionService | ユーザーに再試行を促す |
| APIキー未設定 | AnthropicAPIService | 設定画面への誘導 |
| ネットワークエラー | AnthropicAPIClient | リトライまたはオフライン通知 |
| レート制限 | AnthropicAPIClient | 待機後に自動リトライ |
| MCP接続エラー | MCPConnector | MCPなしで続行（グレースフルデグレード） |

### 6.2 エラー伝播

```
Infrastructure層 → Domain層 → App層 → ユーザー通知
```

各層で適切にエラーを変換し、ユーザーに分かりやすいメッセージを表示します。

## 7. 実装の優先順位

1. **Phase 1**: 基本機能（完了）
   - ✅ 音声認識・音声合成
   - ✅ デバッグUI

2. **Phase 2**: AI連携（実装中）
   - 🔄 AnthropicAPIClient実装
   - ⏳ MCPConnector実装
   - ⏳ 会話UI実装

3. **Phase 3**: UI改善
   - ⏳ 音声波形アニメーション
   - ⏳ 会話履歴表示
   - ⏳ 設定画面

4. **Phase 4**: 品質向上
   - ⏳ ユニットテスト
   - ⏳ エラーハンドリング改善
   - ⏳ パフォーマンス最適化

## 8. 設定と環境変数

### 8.1 必要な環境変数

| 変数名 | 用途 | 必須 |
|--------|------|------|
| ANTHROPIC_API_KEY | Anthropic API認証 | ✓ |
| YUMEMI_OPEN_HANDBOOK_URL | MCPサーバーURL | - |
| YUMEMI_OPEN_HANDBOOK_TransportType | MCP通信方式 | - |

### 8.2 設定の保存先

- **APIキー**: Keychain（セキュア）
- **ユーザー設定**: UserDefaults
- **一時データ**: メモリ内のみ

## 9. セキュリティ考慮事項

1. **APIキーの保護**
   - Keychainに暗号化して保存
   - ログに出力しない
   - Git管理から除外

2. **通信の保護**
   - HTTPS通信のみ
   - 証明書ピンニング（将来）

3. **プライバシー**
   - 音声データは送信しない
   - 会話履歴の適切な管理

## 10. 今後の検討事項

1. **オフライン対応**
   - ローカルLLMの活用
   - キャッシュ戦略

2. **マルチプラットフォーム**
   - iPad対応
   - macOS版

3. **拡張機能**
   - 画像認識
   - ファイル連携
   - Web検索統合
