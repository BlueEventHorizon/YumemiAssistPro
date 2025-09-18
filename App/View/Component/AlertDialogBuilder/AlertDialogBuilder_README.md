# AlertDialogBuilder

SwiftUIのアラートダイアログを簡単に構築・表示するためのビルダーライブラリ

## 概要

AlertDialogBuilderは、SwiftUIのアラート表示を統一的かつ簡潔に扱うためのライブラリです。設定ベースのアプローチにより、複雑なアラートの状態管理を簡素化します。

## 主な機能

- 設定ベースのアラート生成
- プリセット設定による一般的なアラートの簡単作成
- View拡張による簡潔な記述
- エラー、確認、削除などの頻出パターンをサポート

## 基本的な使い方

### 1. シンプルなエラーアラート

```swift
import SwiftUI
import Tools

struct ContentView: View {
    @State private var errorMessage: String?
    
    var body: some View {
        Button("エラーを表示") {
            errorMessage = "ネットワークエラーが発生しました"
        }
        .errorAlert(message: $errorMessage)
    }
}
```

### 2. 確認ダイアログ

```swift
struct ContentView: View {
    @State private var showConfirmation = false
    
    var body: some View {
        Button("確認ダイアログを表示") {
            showConfirmation = true
        }
        .confirmationDialog(
            title: "データを保存しますか？",
            message: "未保存の変更があります",
            isPresented: $showConfirmation,
            onConfirm: {
                // 保存処理
                print("保存しました")
            },
            onCancel: {
                print("キャンセルしました")
            }
        )
    }
}
```

### 3. 削除確認ダイアログ

```swift
struct ItemView: View {
    @State private var showDeleteConfirmation = false
    let itemName = "重要なファイル"
    
    var body: some View {
        Button("削除") {
            showDeleteConfirmation = true
        }
        .deleteConfirmationDialog(
            itemName: itemName,
            isPresented: $showDeleteConfirmation,
            onDelete: {
                // 削除処理
                print("\(itemName)を削除しました")
            }
        )
    }
}
```

## 高度な使い方

### 1. AlertConfigurationを使った複数アラートの管理

```swift
struct ComplexView: View {
    @State private var alertConfig: AlertConfiguration?
    
    var body: some View {
        VStack {
            Button("エラー表示") {
                alertConfig = .error(
                    message: "ファイルが見つかりません"
                )
            }
            
            Button("成功通知") {
                alertConfig = .success(
                    title: "アップロード完了",
                    message: "ファイルが正常にアップロードされました"
                )
            }
            
            Button("確認ダイアログ") {
                alertConfig = .confirmation(
                    title: "ログアウト",
                    message: "本当にログアウトしますか？",
                    onConfirm: {
                        // ログアウト処理
                    }
                )
            }
        }
        .alert(configuration: $alertConfig)
    }
}
```

### 2. カスタム設定でのアラート作成

```swift
struct CustomAlertView: View {
    @State private var alertConfig: AlertConfiguration?
    
    var body: some View {
        Button("カスタムアラート") {
            alertConfig = AlertConfiguration(
                title: "特別な通知",
                message: "これはカスタマイズされたアラートです",
                type: .info,
                primaryButton: .init(
                    title: "了解",
                    role: .regular,
                    action: {
                        print("了解ボタンが押されました")
                    }
                ),
                secondaryButton: .init(
                    title: "詳細を見る",
                    role: .regular,
                    action: {
                        print("詳細画面を表示")
                    }
                )
            )
        }
        .alert(configuration: $alertConfig)
    }
}
```

### 3. 複数の状態を統合管理

```swift
struct MultiStateView: View {
    @State private var showDeleteConfirm = false
    @State private var showNetworkError = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack {
            // コンテンツ
        }
        .alert(configuration: Binding(
            get: {
                if showDeleteConfirm {
                    return .deleteConfirmation(
                        itemName: "予定",
                        onDelete: { /* 削除処理 */ },
                        onCancel: { showDeleteConfirm = false }
                    )
                } else if showNetworkError {
                    return .error(
                        message: "ネットワーク接続を確認してください",
                        onDismiss: { showNetworkError = false }
                    )
                } else if let error = errorMessage {
                    return .error(
                        message: error,
                        onDismiss: { errorMessage = nil }
                    )
                }
                return nil
            },
            set: { _ in }
        ))
    }
}
```

## AlertConfigurationの詳細

### AlertType（アラートの種類）

- `.error` - エラー表示
- `.warning` - 警告表示
- `.success` - 成功通知
- `.info` - 情報表示
- `.confirmation` - 確認ダイアログ
- `.destructive` - 破壊的操作の確認

### ButtonRole（ボタンの役割）

- `.cancel` - キャンセルボタン
- `.destructive` - 破壊的操作ボタン（赤色）
- `.regular` - 通常のボタン

## プリセット設定

AlertConfigurationには便利なプリセットが用意されています：

### error
```swift
AlertConfiguration.error(
    message: "エラーメッセージ",
    onDismiss: { /* 閉じた時の処理 */ }
)
```

### success
```swift
AlertConfiguration.success(
    title: "完了",
    message: "処理が完了しました",
    onDismiss: { /* 閉じた時の処理 */ }
)
```

### confirmation
```swift
AlertConfiguration.confirmation(
    title: "確認",
    message: "続行しますか？",
    confirmTitle: "続行",
    cancelTitle: "キャンセル",
    onConfirm: { /* 確認時の処理 */ },
    onCancel: { /* キャンセル時の処理 */ }
)
```

### deleteConfirmation
```swift
AlertConfiguration.deleteConfirmation(
    itemName: "アイテム名",
    onDelete: { /* 削除処理 */ },
    onCancel: { /* キャンセル処理 */ }
)
```

## View拡張

AlertDialogBuilderは以下のView拡張を提供します：

### alert(configuration:)
AlertConfigurationを使用してアラートを表示

### errorAlert(message:)
エラーメッセージを簡単に表示

### confirmationDialog(title:message:isPresented:onConfirm:onCancel:)
確認ダイアログを表示

### deleteConfirmationDialog(itemName:isPresented:onDelete:)
削除確認ダイアログを表示

## 実装例

実際のプロジェクトでの使用例：

```swift
// ViewModelで状態管理
@Observable
final class SomeViewModel {
    var errorMessage: String?
    var showDeleteConfirmation = false
    
    func deleteItem() {
        // 削除処理
    }
}

// Viewでの利用
struct SomeView: View {
    @State private var viewModel = SomeViewModel()
    
    var body: some View {
        VStack {
            // コンテンツ
        }
        // エラーアラート
        .errorAlert(message: $viewModel.errorMessage)
        // 削除確認
        .deleteConfirmationDialog(
            itemName: "データ",
            isPresented: $viewModel.showDeleteConfirmation,
            onDelete: {
                viewModel.deleteItem()
            }
        )
    }
}
```

## ベストプラクティス

1. **状態の一元管理**: 複数のアラートがある場合は、AlertConfiguration?型の単一プロパティで管理
2. **プリセットの活用**: 一般的なパターンはプリセット設定を使用
3. **View拡張の利用**: シンプルなケースはView拡張メソッドを使用
4. **エラーハンドリング**: エラーメッセージは`errorAlert`拡張で統一的に処理

## 注意事項

- SwiftUI 5.0以降が必要
- 同時に複数のアラートを表示することはできません
- アラートの表示状態は適切にリセットする必要があります