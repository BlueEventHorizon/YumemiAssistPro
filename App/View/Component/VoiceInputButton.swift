import SwiftUI

/// 音声入力ボタン（アニメーション付き）
struct VoiceInputButton: View {
    let isRecording: Bool
    let animationState: VoiceAnimationState
    let onTap: () -> Void

    @State private var phase: Double = 0
    @State private var timer: Timer?
    @State private var rainbowPhase: Double = 0

    // パステルカラー7色
    private let pastelColors: [Color] = [
        Color(red: 1.0, green: 0.8, blue: 0.8), // パステルピンク
        Color(red: 1.0, green: 0.9, blue: 0.8), // パステルオレンジ
        Color(red: 1.0, green: 1.0, blue: 0.8), // パステルイエロー
        Color(red: 0.8, green: 1.0, blue: 0.8), // パステルグリーン
        Color(red: 0.8, green: 0.9, blue: 1.0), // パステルブルー
        Color(red: 0.9, green: 0.8, blue: 1.0), // パステルパープル
        Color(red: 1.0, green: 0.8, blue: 0.9) // パステルローズ
    ]

    // レインボーカラー（赤基調のパステル7色）
    private let rainbowColors: [Color] = [
        Color(red: 1.0, green: 0.6, blue: 0.6), // パステル赤
        Color(red: 1.0, green: 0.8, blue: 0.6), // パステルオレンジ
        Color(red: 1.0, green: 1.0, blue: 0.6), // パステル黄色
        Color(red: 0.6, green: 1.0, blue: 0.6), // パステル緑
        Color(red: 0.6, green: 0.8, blue: 1.0), // パステル青
        Color(red: 0.8, green: 0.6, blue: 1.0), // パステル藍
        Color(red: 1.0, green: 0.6, blue: 0.8) // パステル紫
    ]

    var body: some View {
        GeometryReader { _ in
            ZStack {
                // 背景のアニメーション
                if animationState != .idle {
                    Canvas { context, size in
                        drawAnimatedGradient(
                            context: context,
                            size: size,
                            phase: phase,
                            state: animationState
                        )
                    }
                    .blur(radius: 8)
                    .opacity(0.8)
                }

                // マイクボタン
                ZStack {
                    if isRecording {
                        // 音声認識中は円自体にうねるグラデーションアニメーション
                        Canvas { context, size in
                            drawWavyGradient(context: context, size: size)
                        }
                        .frame(width: 60, height: 60)
                        .clipShape(Circle())
                    } else {
                        // 通常時はテーマ色
                        Circle()
                            .fill(Theme.Button.primary)
                    }

                    Image(systemName: "mic.fill")
                        .font(.title2)
                        .foregroundColor(Theme.Button.textOnPrimary)
                }
                .scaleEffect(isRecording ? 0.9 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: isRecording)
            }
        }
        .onAppear {
            startAnimation()
        }
        .onDisappear {
            stopAnimation()
        }
        .onTapGesture {
            onTap()
        }
    }

    /// アニメーション付きグラデーションを描画
    private func drawAnimatedGradient(
        context: GraphicsContext,
        size: CGSize,
        phase: Double,
        state: VoiceAnimationState
    ) {
        let centerX = size.width / 2
        let centerY = size.height / 2
        let baseRadius = min(size.width, size.height) / 2

        // 状態に応じたパラメータ
        let (speed, waveCount, amplitude) = animationParameters(for: state)

        // 不定形のパスを生成
        let path = Path { path in
            let points = 24

            for i in 0..<points {
                let angle = Double(i) * (360.0 / Double(points)) * .pi / 180.0

                // 複数の波を合成して不定形を作る
                var radius = baseRadius
                for wave in 0..<waveCount {
                    let wavePhase = phase * speed + Double(wave) * .pi / Double(waveCount)
                    let waveAmplitude = baseRadius * amplitude / Double(wave + 1)
                    radius += sin(angle * Double(wave + 2) + wavePhase) * waveAmplitude
                }

                let x = centerX + cos(angle) * radius
                let y = centerY + sin(angle) * radius

                if i == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            path.closeSubpath()
        }

        // グラデーションを適用
        let colors = gradientColors(for: state, phase: phase)
        let gradient = Gradient(colors: colors)

        context.fill(
            path,
            with: .radialGradient(
                gradient,
                center: CGPoint(x: centerX, y: centerY),
                startRadius: 0,
                endRadius: baseRadius
            )
        )
    }

    /// 状態に応じたアニメーションパラメータ
    private func animationParameters(for state: VoiceAnimationState) -> (speed: Double, waveCount: Int, amplitude: Double) {
        switch state {
        case .idle:
            (0.5, 2, 0.1)
        case .listening:
            (1.0, 3, 0.2)
        case .processing:
            (2.0, 5, 0.3)
        case .speaking:
            (1.5, 4, 0.25)
        }
    }

    /// 状態に応じたグラデーションカラー
    private func gradientColors(for state: VoiceAnimationState, phase: Double) -> [Color] {
        let colorCount = 3
        var colors: [Color] = []

        // フェーズに基づいて色を選択
        let startIndex = Int(phase * 0.5) % pastelColors.count

        for i in 0..<colorCount {
            let index = (startIndex + i * 2) % pastelColors.count
            colors.append(pastelColors[index])
        }

        // 状態に応じて明度を調整
        let opacity: Double = switch state {
        case .idle: 0.5
        case .listening: 0.7
        case .processing: 0.9
        case .speaking: 0.8
        }

        return colors.map { $0.opacity(opacity) }
    }

    /// うねるグラデーションを描画
    private func drawWavyGradient(context: GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)

        // 波のパラメータ
        let waveAmplitude = size.width * 0.3

        // グラデーションの位置を波形に変化させる
        let offset = sin(rainbowPhase * .pi / 180) * waveAmplitude
        let offset2 = cos(rainbowPhase * .pi / 180 * 1.5) * waveAmplitude * 0.7

        // 色の配列をフェーズに応じてシフト
        let phaseIndex = Int(rainbowPhase / 20) % rainbowColors.count
        var shiftedColors: [Color] = []
        for i in 0..<rainbowColors.count {
            let index = (i + phaseIndex) % rainbowColors.count
            shiftedColors.append(rainbowColors[index])
        }
        // グラデーションを繰り返すために最初の色を追加
        shiftedColors.append(shiftedColors[0])

        let gradient = Gradient(colors: shiftedColors)

        // うねるグラデーションを描画
        let center = CGPoint(x: size.width / 2 + offset, y: size.height / 2 + offset2)

        context.fill(
            Path(rect),
            with: .radialGradient(
                gradient,
                center: center,
                startRadius: 0,
                endRadius: size.width * 0.8
            )
        )
    }

    /// レインボーグラデーションを作成
    private func createRainbowGradient() -> [Color] {
        var colors: [Color] = []
        let totalColors = rainbowColors.count * 2 // 滑らかなグラデーションのため倍にする

        for i in 0..<totalColors {
            let baseIndex = i % rainbowColors.count
            let nextIndex = (i + 1) % rainbowColors.count
            let fraction = Double(i % 2) * 0.5

            // 隣接する色を補間
            colors.append(rainbowColors[baseIndex])
            if fraction > 0 {
                colors.append(
                    Color(
                        red: rainbowColors[baseIndex].components.red * (1 - fraction) + rainbowColors[nextIndex].components.red * fraction,
                        green: rainbowColors[baseIndex].components.green * (1 - fraction) + rainbowColors[nextIndex].components.green * fraction,
                        blue: rainbowColors[baseIndex].components.blue * (1 - fraction) + rainbowColors[nextIndex].components.blue * fraction
                    )
                )
            }
        }

        return colors
    }

    /// アニメーションを開始（5FPS）
    private func startAnimation() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { _ in
            Task { @MainActor in
                withAnimation(.linear(duration: 0.2)) {
                    phase += 1
                    rainbowPhase += 20 // レインボーグラデーションの回転速度
                }
            }
        }
    }

    /// アニメーションを停止
    private func stopAnimation() {
        timer?.invalidate()
        timer = nil
    }
}

/// 音声アニメーションの状態
enum VoiceAnimationState: Sendable, Equatable {
    case idle // 待機中
    case listening // 音声入力中
    case processing // 処理中
    case speaking // 回答中
}

extension Color {
    /// Color components for interpolation
    var components: (red: Double, green: Double, blue: Double) {
        let uiColor = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (Double(red), Double(green), Double(blue))
    }
}
