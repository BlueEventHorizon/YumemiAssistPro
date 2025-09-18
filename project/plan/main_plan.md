# YumemiAssistPro 開発計画書

## 概要
音声対話型AIアシスタントアプリの開発計画。Anthropic Claude APIとMCP（Model Context Protocol）を活用し、自然な音声対話を実現する。

## 開発フェーズ

### Phase 0: 準備・設計 ✅
- [x] 仕様書作成（spec.md）
- [x] 設計書作成（design.md）
- [x] アーキテクチャ設計（Clean Architecture）
- [x] 開発環境構築

### Phase 1: Domain層実装 ✅
- [x] Entity/ValueObject定義
  - [x] ChatContext
  - [x] AnthropicResponse
  - [x] MCPContext
- [x] Service実装（Actor pattern）
  - [x] SpeechRecognitionService（音声認識）
  - [x] SpeechSynthesisService（音声合成）
  - [x] AnthropicAPIService（Claude API連携）
  - [x] MCPConnectionService（MCP基盤）
- [x] Repository Protocol定義
- [x] エラー型定義

### Phase 2: Infrastructure層実装 ✅
- [x] APIClient実装
  - [x] AnthropicAPIClient（HTTP通信）
  - [x] XMLタグフィルタリング機能
- [x] MCP実装
  - [x] SimpleMCPClient（独自実装）
  - [x] MCP接続管理
  - [x] リソース取得機能
  - [x] エンドポイント自動発見
- [x] DataStore実装
  - [x] 既存DataStoreの活用

### Phase 3: DI層実装 ✅
- [x] ServiceFactory
  - [x] 各サービスの初期化
  - [x] Mock実装（テスト用）
- [x] DataStoreFactory
  - [x] APIClient初期化
  - [x] SimpleMCPClient初期化

### Phase 4: UI層実装（基本機能） ✅
- [x] テスト画面
  - [x] SpeechTestView（音声機能テスト）
  - [x] AIChatTestView（統合テスト）
  - [x] APITestDebugView（API通信デバッグ）
- [x] ViewModel実装
  - [x] SpeechTestViewModel
  - [x] AIChatTestViewModel
- [x] 権限管理UI
- [x] エラー表示UI

### Phase 5: UI層実装（本番機能） ⏳
- [ ] メイン会話画面
  - [ ] 音声波形アニメーション（グラデーション）
  - [ ] 会話開始/終了ボタン
  - [ ] コンテキスト状態表示
- [ ] 設定画面
  - [ ] APIキー設定
  - [ ] MCP接続設定
  - [ ] 音声設定
- [ ] ナビゲーション構造
  - [ ] TabView構成
  - [ ] 画面遷移実装

### Phase 6: 統合・品質向上 ⏳
- [ ] エンドツーエンドテスト
  - [ ] 音声入力→AI処理→音声出力
  - [ ] MCP連携動作確認
- [ ] パフォーマンス最適化
  - [ ] メモリ使用量最適化
  - [ ] レスポンス速度改善
- [ ] エラーハンドリング強化
- [ ] アクセシビリティ対応

### Phase 7: リリース準備 ⏳
- [ ] App Store申請準備
- [ ] ドキュメント整備
- [ ] セキュリティ監査
- [ ] 最終テスト

## 優先実装項目（現在）

### 1. MCP実装 ✅ 完了
```
Infrastructure/APIClient/SimpleMCPClient.swift
- 独自実装によるHTTP/HTTPS接続
- 設定の読み込みと永続化
- 自動接続機能
- XMLタグフィルタリング
```

### 2. メイン会話UI実装 🚨 進行中
```
App/View/ChatView.swift
- 音声波形アニメーション
- グラデーション表示（7色パステル）
- レスポンシブ対応
```

### 3. 統合テスト 🔄 部分完了
```
- MCPサーバー接続テスト ✅
- 完全な会話フローテスト ✅
- エラーケーステスト（追加予定）
```

## 技術的課題と対応

### 解決済み ✅
- 音声認識の継続処理（エラー時も停止しない）
- 句読点の自動追加（音声の間隔検出）
- 環境変数からのAPIキー取得
- MCP接続の実装（SimpleMCPClient独自実装）
- MCPサーバーとの接続確立
- XMLタグのフィルタリング
- MCP自動接続機能
- 「ゆめみ」の音声認識精度向上

### 未解決 ⚠️
- 音声波形アニメーションの実装方法
- 複数MCPサーバーの対応
- エラーケースの網羅的なテスト

## リスクと対策

| リスク | 影響度 | 対策 | 状況 |
|--------|--------|------|------|
| MCP-Swift-SDK統合の複雑性 | 高 | 独自実装により解決 | ✅ 解決済み |
| 音声認識精度 | 中 | contextualStrings追加で改善 | ✅ 解決済み |
| APIレート制限 | 中 | キャッシュとリトライ機構 | 🔄 対応中 |
| ネットワーク遅延 | 低 | 非同期処理とローディング表示 | ✅ 実装済み |
| XMLタグ表示問題 | 高 | 3層防御で完全除去 | ✅ 解決済み |

## スケジュール目安（更新版）

- Phase 2完了（MCP実装）: ✅ 完了（2025年7月26日）
- Phase 5完了（本番UI）: 2週間（進行中）
- Phase 6完了（品質向上）: 1週間
- Phase 7完了（リリース）: 1週間

残り期間: 約4週間

## 次のアクション

1. 音声波形アニメーションUI実装
2. 設定画面のUI実装
3. エラーケースの網羅的テスト実施
4. パフォーマンス最適化

## 実装完了項目（2025年7月26日時点）

### MCP関連
- ✅ SimpleMCPClient独自実装
- ✅ MCP自動接続機能
- ✅ リソース取得（複数フィールド対応）
- ✅ XMLタグ完全除去（3層防御）

### 音声認識関連
- ✅ 「ゆめみ」認識精度向上
- ✅ 句読点自動追加
- ✅ エラー時の継続処理

### API連携
- ✅ Anthropic API統合
- ✅ stop_sequences実装
- ✅ MCPコンテキスト自動生成
