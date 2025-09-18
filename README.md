# YumemiAssistPro

iOS向け音声対話型AIアシスタントアプリ

## 概要

YumemiAssistProは、音声認識と音声合成を使用してAIと自然な対話ができるiOSアプリケーションです。Anthropic Claude APIとMCP（Model Context Protocol）サーバー連携により、高度なコンテキスト理解と応答生成を実現しています。

## 主な機能

- 🎙️ **音声対話**: 音声入力によるAIとの自然な会話
- 🤖 **Claude API連携**: Anthropic Claude APIによる高品質な応答生成
- 🔧 **MCP連携**: MCPサーバー（Notion等）との連携によるコンテキスト拡張
- 💬 **チャット形式UI**: 見やすいチャット形式の会話インターフェース
- ⚙️ **設定管理**: APIキーとMCPサーバー情報の安全な管理

## 技術スタック

### プラットフォーム
- iOS 17.6以上
- iPhone専用（ポートレートモード）
- Swift 6.1

### アーキテクチャ
- Clean Architecture
- Actor-based Concurrency
- SwiftUI + Observation Framework

### 主要フレームワーク
- **音声認識**: Speech Framework
- **音声合成**: AVSpeechSynthesizer
- **API連携**: Anthropic Claude API + MCP Connector
- **データ保護**: Keychain（APIキー）、UserDefaults（MCP設定）

## セットアップ

### 必要条件
- Xcode 15.0以上
- iOS 17.6以上のiPhone実機またはシミュレータ
- Anthropic API Key

## 使い方

1. **初回起動**
   - 設定画面が自動的に開きます
   - Anthropic APIキーを入力
   - 必要に応じてMCPサーバー情報を設定

2. **音声対話**
   - マイクボタンを押しながら話しかける
   - AIからの応答は自動的に音声で再生

3. **MCP連携**
   - 設定画面でMCPサーバー情報を入力
   - 接続中は画面上部に緑色のインジケーター表示

## プロジェクト構成

```
YumemiAssistPro/
├── App/                # UI層（View, ViewModel）
├── Domain/             # ビジネスロジック層
├── Infrastructure/     # 外部連携層
├── Library/            # 再利用可能コンポーネント
│   ├── ChatLib/        # チャットAPI連携
│   └── SpeechLib/      # 音声処理
├── DI/                 # 依存性注入
└── Tools/              # 共通ユーティリティ
```

## ライセンス

MIT License - 詳細は[LICENSE](./LICENSE)ファイルを参照してください。
