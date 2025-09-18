# 概要

- 音声で、ユーザとAIが対話します。
  - UIはチャット形式です。
  - <img width="640" src="./images/chat.png">

- 検知した音声が質問の場合は、LLMとMCPサーバのコンテキストによって、回答を生成し、ユーザに音声で返します。
- 質問でない場合は、MCPサーバを使わず、AIがよしなに相手してください。このあたりはLLMに対する指定になるかと思います。

## 主要機能

- 音声認識・合成によるAIとの対話
- Anthropic Claude APIを使用したAI応答生成
- MCPサーバー連携によるコンテキスト拡張
- 設定画面でのAPIキー・MCP情報管理

## 技術

### 外部接続情報

- Anthropic API を使い、LLMとMCPサーバへの接続を行います。
  - API仕様：https://docs.anthropic.com/en/api/messages

- API キー：
  - 設定画面から入力する
  - Keychainに安全に保存する
  - 未設定時は起動時に自動で設定画面へ遷移する
- MCP情報：
  - サーバー名、コマンド、引数、環境変数など
  - 設定画面から入力する
  - UserDefaultsに永続化する

### Anthropic APIとMCPの統合方法

Claude の Messages API から直接リモートMCPサーバーに接続できるMCP Connectorを使います

- MCP Connector仕様
  - https://docs.anthropic.com/ja/docs/agents-and-tools/mcp-connector
  
### 音声処理

- 音声認識: AVSpeechFramework、Speech Framework
- 音声合成: AVSpeechSynthesizer
- リアルタイム処理: 音声入力は、押下時のみ
- 言語対応: 日本語のみ

#### シミュレータでSFSpeechRecognizerを使用しようとするとエラーが発生するので対策を実施する

```swift
#if targetEnvironment(simulator)
// シミュレータでは、マイク入力をdisableし
// キーボードで、テキストで送信する形のみにする
#else
// 実機用のSpeech Framework実装
#endif
```

### API連携

- APIキー管理: 
  - 設定画面で入力し、Keychainに永続化すること
- エラーハンドリング: 
  - API失敗時にダイアログ表示
- レート制限
  - API呼び出し頻度の制御は、なし

### MCP連携について

- MCP Swift SDK: 現在のプロジェクトに組み込み済み
- MCPサーバー: 接続予定のMCPサーバーはNotion MCPサーバです
- コンテキスト管理: 開始、終了ボタンをつけて、コンテキストのライフサイクルを管理します。
- 接続状態表示: MCP接続中の場合のみ、ヘッダーに緑色のインジケーターを表示します。

## 構造

- 音声認識・合成は Domain/Service内で実装し、Infrastructureは使わない
- Anthropic API / MCPは、Infrastructureに実装する。

## UI

ナビゲーションタブは必要ない
設定画面へ遷移するためのボタンを、トップ右のナビゲーションバーに設置する
