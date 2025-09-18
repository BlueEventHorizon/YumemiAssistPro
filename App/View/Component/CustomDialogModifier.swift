//
//  CustomDialogModifier.swift
//  TemplateApp
//
//  Created by k_terada on 2025/06/27.
//

import Foundation
import SwiftUI

/// 半透明背景ビュー
struct TranslucentView: UIViewRepresentable {
    let color: Color

    init(color: Color = .secondary.opacity(0.5)) {
        self.color = color
    }

    private class BackgroundClearView: UIView {
        private let color: UIColor

        init(color: UIColor) {
            self.color = color

            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()

            superview?.superview?.backgroundColor = color
        }
    }

    func makeUIView(context: Context) -> UIView {
        BackgroundClearView(color: UIColor(color))
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

/// アイテムベースのカスタムダイアログModifier
private struct CustomDialogItemModifier<Item: Identifiable & Equatable, ModalDialogContent: View>: ViewModifier {
    @Binding var item: Item?
    @ViewBuilder let dialogContent: (Item) -> ModalDialogContent

    func body(content: Content) -> some View {
        content
            .onChange(of: item) {
                UIView.setAnimationsEnabled(false)
            }
            .fullScreenCover(item: $item, content: { item in
                ZStack {
                    dialogContent(item)
                }
                .background {
                    TranslucentView()
                }
                .onAppear {
                    if !UIView.areAnimationsEnabled {
                        UIView.setAnimationsEnabled(true)
                    }
                }
                .onDisappear {
                    if !UIView.areAnimationsEnabled {
                        UIView.setAnimationsEnabled(true)
                    }
                }
            })
    }
}

/// Bool状態ベースのカスタムダイアログModifier
private struct CustomDialogModifier<ModalDialogContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    var onDismiss: (() -> Void)? = nil
    @ViewBuilder let dialogContent: () -> ModalDialogContent

    func body(content: Content) -> some View {
        content
            .onChange(of: isPresented) {
                UIView.setAnimationsEnabled(false)
            }
            .fullScreenCover(isPresented: $isPresented, onDismiss: onDismiss) {
                ZStack {
                    dialogContent()
                }
                .background {
                    TranslucentView()
                }
                .onAppear {
                    if !UIView.areAnimationsEnabled {
                        UIView.setAnimationsEnabled(true)
                    }
                }
                .onDisappear {
                    if !UIView.areAnimationsEnabled {
                        UIView.setAnimationsEnabled(true)
                    }
                }
            }
    }
}

extension View {
    /// カスタムダイアログ表示（アイテムベース）
    func customDialog<Item: Identifiable & Equatable>(
        item: Binding<Item?>,
        @ViewBuilder content: @escaping (Item) -> some View
    ) -> some View {
        modifier(CustomDialogItemModifier(item: item, dialogContent: content))
    }

    /// カスタムダイアログ表示（ID指定アイテムベース）
    func customDialog<Item: Equatable, ID: Hashable>(
        item: Binding<Item?>,
        id: KeyPath<Item, ID>,
        @ViewBuilder content: @escaping (Item) -> some View
    ) -> some View {
        modifier(
            CustomDialogItemModifier(
                item: item[id: id] as Binding<Identified<ID, Item>?>,
                dialogContent: { _ in
                    if let item = item.wrappedValue {
                        content(item)
                    }
                }
            )
        )
    }

    /// カスタムダイアログ表示（Bool状態ベース）
    func customDialog(
        isPresented: Binding<Bool>,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(CustomDialogModifier(
            isPresented: isPresented,
            onDismiss: onDismiss,
            dialogContent: content
        ))
    }
}

/// ID付き値ラッパー
struct Identified<ID: Hashable, Value>: Identifiable {
    let id: ID
    let initialValue: Value
}

extension Identified: Equatable where Value: Equatable {}

extension Optional {
    subscript<ID: Hashable>(id keyPath: KeyPath<Wrapped, ID>) -> Identified<ID, Wrapped>? {
        get { map { Identified(id: $0[keyPath: keyPath], initialValue: $0) } }
        set { if newValue == nil { self = nil } }
    }
}

#Preview {
    struct Item: Identifiable, Equatable {
        var id: String {
            title
        }

        let title: String
        let content: String
    }

    struct AlertItemPreview: View {
        @State var item: Item?

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text("背景")

                Button("ダイアログ表示") {
                    item = .init(title: "これはダイアログです", content: "ダイアログダイアログダイアログ")
                }

                Button("もう一つのダイアログ表示") {
                    item = .init(title: "これはもう一つのダイアログです", content: "ダイアログ？ダイアログ？ダイアログ？")
                }

                Spacer()
            }
            .customDialog(item: $item) { _ in
                VStack {
                    Text("モーダルダイアログ")
                    Button("OK") {}
                }
            }
        }
    }

    return AlertItemPreview()
}

#Preview {
    struct AlertPresentedView: View {
        enum Destination {
            case text
            case image
        }

        @State var destination: Destination?

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Button("文字ダイアログ表示") {
                    destination = .text
                }

                Button("画像ダイアログ表示") {
                    destination = .image
                }

                Spacer()
            }
            .background(.secondary)
            .customDialog(isPresented: .constant(destination == .image)) {
                VStack {
                    Image(systemName: "heart.fill")
                    Button("OK") {}
                }
                .padding(.horizontal)
            }
            .customDialog(isPresented: .constant(destination == .text)) {
                VStack {
                    Text("モーダルダイアログ")
                    Button("OK") {}
                }
            }
        }
    }

    return AlertPresentedView()
}
