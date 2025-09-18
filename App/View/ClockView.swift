//
//  ClockView.swift
//  TemplateApp
//
//  Created by k_terada on 2025/05/22.
//

import SwiftUI

struct ClockView: View {
    @State private var currentTime = Date()

    // パステル調のカラーパレット
    private let pastelColors: [Color] = [
        Color(red: 1.0, green: 0.8, blue: 0.8), // パステルピンク
        Color(red: 0.8, green: 1.0, blue: 0.8), // パステルグリーン
        Color(red: 0.8, green: 0.8, blue: 1.0), // パステルブルー
        Color(red: 1.0, green: 1.0, blue: 0.8), // パステルイエロー
        Color(red: 1.0, green: 0.9, blue: 0.8), // パステルオレンジ
        Color(red: 0.9, green: 0.8, blue: 1.0), // パステルパープル
    ]

    var body: some View {
        ZStack {
            // グラデーション背景
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.95, blue: 1.0),
                    Color(red: 1.0, green: 0.95, blue: 0.95)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 40) {
                // タイトル
                Text("カラフル時計")
                    .font(.title)
                    .fontWeight(.light)
                    .foregroundColor(.gray)

                // メインの時計表示
                DigitalClockView(time: currentTime, colors: pastelColors)

                Spacer()
            }
            .padding(.top, 80)
        }
        .onAppear {
            startTimer()
        }
    }

    /// タイマーを開始して1秒ごとに時刻を更新
    private func startTimer() {
        Task { @MainActor in
            while !Task.isCancelled {
                currentTime = Date()
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1秒待機
            }
        }
    }
}

/// デジタル時計のコンポーネント
struct DigitalClockView: View {
    let time: Date
    let colors: [Color]

    @State private var breathingScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.4
    @State private var secondBounce: Bool = false
    @State private var rotationPhase: Double = 0
    @State private var previousSecond: Int = 0

    var currentSecond: Int {
        Calendar.current.component(.second, from: time)
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack(spacing: 15) {
                // 時 - 穏やかな呼吸アニメーション
                TimeUnitView(
                    value: Calendar.current.component(.hour, from: time),
                    color: colors[0],
                    label: "時",
                    breathingScale: breathingScale,
                    rotationPhase: rotationPhase
                )

                // 区切り文字 - パルス効果
                Text(":")
                    .font(.system(size: 60, weight: .ultraLight))
                    .foregroundColor(.gray)
                    .opacity(pulseOpacity)
                    .scaleEffect(1.0 + (1.0 - pulseOpacity) * 0.3)

                // 分 - 穏やかな呼吸アニメーション
                TimeUnitView(
                    value: Calendar.current.component(.minute, from: time),
                    color: colors[1],
                    label: "分",
                    breathingScale: breathingScale,
                    rotationPhase: rotationPhase + 1.0
                )

                // 区切り文字 - パルス効果
                Text(":")
                    .font(.system(size: 60, weight: .ultraLight))
                    .foregroundColor(.gray)
                    .opacity(pulseOpacity)
                    .scaleEffect(1.0 + (1.0 - pulseOpacity) * 0.3)

                // 秒 - ダイナミックなバウンス効果
                TimeUnitView(
                    value: currentSecond,
                    color: colors[2],
                    label: "秒",
                    breathingScale: breathingScale,
                    rotationPhase: rotationPhase + 2.0,
                    isSecondUnit: true,
                    secondBounce: secondBounce
                )
            }

            // サブ情報：現在の日付 - 浮遊効果
            Text(DateFormatter.dateFormatter.string(from: time))
                .font(.caption)
                .foregroundColor(.gray)
                .padding(.top, 10)
                .offset(y: sin(rotationPhase * 0.5) * 3)
        }
        .onAppear {
            startContinuousAnimations()
        }
        .onChange(of: currentSecond) { _, _ in
            triggerSecondChangeAnimation()
        }
    }

    /// 継続的なアニメーション開始
    private func startContinuousAnimations() {
        // 呼吸アニメーション（ゆっくり）
        withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
            breathingScale = 1.05
        }

        // パルスアニメーション（中速）
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseOpacity = 0.8
        }

        // 回転フェーズ（無限ループ）
        withAnimation(.linear(duration: 8.0).repeatForever(autoreverses: false)) {
            rotationPhase = 2 * .pi
        }
    }

    /// 秒が変わった時の特別なアニメーション
    private func triggerSecondChangeAnimation() {
        // 強力なバウンス効果
        withAnimation(.spring(response: 0.4, dampingFraction: 0.3, blendDuration: 0.2)) {
            secondBounce.toggle()
        }

        // 短時間の色彩強調
        withAnimation(.easeOut(duration: 0.2)) {
            // この部分は TimeUnitView 内で処理
        }
    }
}

/// 時分秒の単位表示コンポーネント
struct TimeUnitView: View {
    let value: Int
    let color: Color
    let label: String
    let breathingScale: CGFloat
    let rotationPhase: Double
    var isSecondUnit: Bool = false
    var secondBounce: Bool = false

    var body: some View {
        VStack(spacing: 8) {
            // 数値表示
            Text(String(format: "%02d", value))
                .font(.system(size: 48, weight: .medium, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [
                                    color,
                                    color.opacity(0.7)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(
                            color: color.opacity(0.4),
                            radius: isSecondUnit ? 12 : 8,
                            x: 0,
                            y: isSecondUnit ? 6 : 4
                        )
                )
                // 基本的な呼吸効果
                .scaleEffect(breathingScale)
                // 微妙な3D回転
                .rotation3DEffect(
                    .degrees(sin(rotationPhase) * 10),
                    axis: (x: 1, y: sin(rotationPhase + 1) * 0.5, z: 0)
                )
                // 秒ユニット専用のバウンス効果
                .scaleEffect(isSecondUnit && secondBounce ? 1.2 : 1.0)
                .rotationEffect(.degrees(isSecondUnit && secondBounce ? 5 : 0))
                // パースペクティブ効果
                .rotation3DEffect(
                    .degrees(breathingScale > 1.02 ? 5 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )

            // ラベル
            Text(label)
                .font(.caption2)
                .foregroundColor(.gray)
                .offset(y: sin(rotationPhase + Double(value)) * 2)
        }
    }
}

/// 日付フォーマッター
extension DateFormatter {
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 (E)"
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter
    }()
}
