//
//  AlertDialogBuilder.swift
//  Tools
//
//  Created by k_terada on 2025/08/12
//

import SwiftUI

/// アラートダイアログを構築するビルダー
public struct AlertDialogBuilder {
    /// 設定からSwiftUIのAlertを生成
    public static func build(from configuration: AlertConfiguration) -> Alert {
        switch configuration.type {
        case .error, .warning, .info, .success:
            buildSingleButtonAlert(configuration)
        case .confirmation, .destructive:
            buildTwoButtonAlert(configuration)
        }
    }

    /// 単一ボタンのアラートを生成
    private static func buildSingleButtonAlert(_ configuration: AlertConfiguration) -> Alert {
        let dismissButton = configuration.primaryButton.map { button in
            Alert.Button.default(Text(button.title), action: button.action)
        } ?? Alert.Button.default(Text("OK"))

        if let message = configuration.message {
            return Alert(
                title: Text(configuration.title),
                message: Text(message),
                dismissButton: dismissButton
            )
        } else {
            return Alert(
                title: Text(configuration.title),
                dismissButton: dismissButton
            )
        }
    }

    /// 2ボタンのアラートを生成
    private static func buildTwoButtonAlert(_ configuration: AlertConfiguration) -> Alert {
        let primaryButton: Alert.Button
        let secondaryButton: Alert.Button

        // プライマリボタンの設定
        if let primary = configuration.primaryButton {
            switch primary.role {
            case .destructive:
                primaryButton = .destructive(Text(primary.title), action: primary.action)
            case .cancel:
                primaryButton = .cancel(Text(primary.title), action: primary.action)
            default:
                primaryButton = .default(Text(primary.title), action: primary.action)
            }
        } else {
            primaryButton = .default(Text("OK"))
        }

        // セカンダリボタンの設定
        if let secondary = configuration.secondaryButton {
            switch secondary.role {
            case .destructive:
                secondaryButton = .destructive(Text(secondary.title), action: secondary.action)
            case .cancel:
                secondaryButton = .cancel(Text(secondary.title), action: secondary.action)
            default:
                secondaryButton = .default(Text(secondary.title), action: secondary.action)
            }
        } else {
            secondaryButton = .cancel(Text("キャンセル"))
        }

        if let message = configuration.message {
            return Alert(
                title: Text(configuration.title),
                message: Text(message),
                primaryButton: primaryButton,
                secondaryButton: secondaryButton
            )
        } else {
            return Alert(
                title: Text(configuration.title),
                primaryButton: primaryButton,
                secondaryButton: secondaryButton
            )
        }
    }
}

// MARK: - View拡張

public extension View {
    /// AlertConfigurationを使用してアラートを表示
    func alert(configuration: Binding<AlertConfiguration?>) -> some View {
        let isPresented = Binding<Bool>(
            get: { configuration.wrappedValue != nil },
            set: { if !$0 { configuration.wrappedValue = nil } }
        )

        return self.alert(isPresented: isPresented) {
            if let config = configuration.wrappedValue {
                AlertDialogBuilder.build(from: config)
            } else {
                // フォールバック（通常は到達しない）
                Alert(title: Text(""))
            }
        }
    }

    /// 簡易的なエラーアラート表示
    func errorAlert(message: Binding<String?>) -> some View {
        let isPresented = Binding<Bool>(
            get: { message.wrappedValue != nil },
            set: { if !$0 { message.wrappedValue = nil } }
        )

        return self.alert(isPresented: isPresented) {
            Alert(
                title: Text("エラー"),
                message: message.wrappedValue.map { Text($0) },
                dismissButton: .default(Text("OK")) {
                    message.wrappedValue = nil
                }
            )
        }
    }

    /// 簡易的な確認ダイアログ表示
    func confirmationDialog(
        title: String,
        message: String? = nil,
        isPresented: Binding<Bool>,
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> some View {
        self.alert(isPresented: isPresented) {
            Alert(
                title: Text(title),
                message: message.map { Text($0) },
                primaryButton: .default(Text("OK"), action: onConfirm),
                secondaryButton: .cancel(Text("キャンセル"), action: onCancel)
            )
        }
    }

    /// 削除確認ダイアログ表示
    func deleteConfirmationDialog(
        itemName: String,
        isPresented: Binding<Bool>,
        onDelete: @escaping () -> Void
    ) -> some View {
        self.alert(isPresented: isPresented) {
            Alert(
                title: Text("削除の確認"),
                message: Text("\(itemName)を削除してもよろしいですか？この操作は取り消せません。"),
                primaryButton: .destructive(Text("削除"), action: onDelete),
                secondaryButton: .cancel()
            )
        }
    }
}
