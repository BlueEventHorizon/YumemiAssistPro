//
//  AlertConfiguration.swift
//  Tools
//
//  Created by k_terada on 2025/08/12
//

import SwiftUI

/// アラートダイアログの設定
public struct AlertConfiguration {
    /// アラートのタイトル
    public let title: String

    /// アラートのメッセージ（オプション）
    public let message: String?

    /// プライマリボタンの設定
    public let primaryButton: ButtonConfiguration?

    /// セカンダリボタンの設定（オプション）
    public let secondaryButton: ButtonConfiguration?

    /// アラートの種類
    public let type: AlertType

    /// アラートの種類
    public enum AlertType {
        case error
        case warning
        case success
        case info
        case confirmation
        case destructive
    }

    /// ボタンの設定
    public struct ButtonConfiguration {
        public let title: String
        public let role: ButtonRole?
        public let action: () -> Void

        public enum ButtonRole {
            case cancel
            case destructive
            case regular
        }

        public init(
            title: String,
            role: ButtonRole? = nil,
            action: @escaping () -> Void = {}
        ) {
            self.title = title
            self.role = role
            self.action = action
        }
    }

    /// 初期化
    public init(
        title: String,
        message: String? = nil,
        type: AlertType = .info,
        primaryButton: ButtonConfiguration? = nil,
        secondaryButton: ButtonConfiguration? = nil
    ) {
        self.title = title
        self.message = message
        self.type = type
        self.primaryButton = primaryButton
        self.secondaryButton = secondaryButton
    }
}

// MARK: - プリセット設定

public extension AlertConfiguration {
    /// エラーアラートの設定を作成
    static func error(
        message: String?,
        onDismiss: @escaping () -> Void = {}
    ) -> AlertConfiguration {
        AlertConfiguration(
            title: "エラー",
            message: message,
            type: .error,
            primaryButton: ButtonConfiguration(
                title: "OK",
                action: onDismiss
            )
        )
    }

    /// 成功通知の設定を作成
    static func success(
        title: String = "完了",
        message: String? = nil,
        onDismiss: @escaping () -> Void = {}
    ) -> AlertConfiguration {
        AlertConfiguration(
            title: title,
            message: message,
            type: .success,
            primaryButton: ButtonConfiguration(
                title: "OK",
                action: onDismiss
            )
        )
    }

    /// 確認ダイアログの設定を作成
    static func confirmation(
        title: String,
        message: String? = nil,
        confirmTitle: String = "OK",
        cancelTitle: String = "キャンセル",
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> AlertConfiguration {
        AlertConfiguration(
            title: title,
            message: message,
            type: .confirmation,
            primaryButton: ButtonConfiguration(
                title: confirmTitle,
                action: onConfirm
            ),
            secondaryButton: ButtonConfiguration(
                title: cancelTitle,
                role: .cancel,
                action: onCancel
            )
        )
    }

    /// 削除確認ダイアログの設定を作成
    static func deleteConfirmation(
        itemName: String,
        onDelete: @escaping () -> Void,
        onCancel: @escaping () -> Void = {}
    ) -> AlertConfiguration {
        AlertConfiguration(
            title: "削除の確認",
            message: "\(itemName)を削除してもよろしいですか？この操作は取り消せません。",
            type: .destructive,
            primaryButton: ButtonConfiguration(
                title: "削除",
                role: .destructive,
                action: onDelete
            ),
            secondaryButton: ButtonConfiguration(
                title: "キャンセル",
                role: .cancel,
                action: onCancel
            )
        )
    }
}
