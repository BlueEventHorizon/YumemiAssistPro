import Domain
import SwiftUI
import Tools

/// 音声機能テスト用のView
public struct SpeechTestView: View {
    @State private var viewModel: SpeechTestViewModel?
    @State private var textToSpeak = ""
    @Environment(ServiceFactory.self) private var serviceFactory

    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 権限セクション
                permissionSection

                Divider()

                // 音声認識セクション
                speechRecognitionSection

                Divider()

                // 音声合成セクション
                speechSynthesisSection

                // エラー表示
                if let errorMessage = viewModel?.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            .padding()
        }
        .navigationTitle("音声機能テスト")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            if viewModel == nil {
                viewModel = SpeechTestViewModel(
                    speechRecognitionService: serviceFactory.speechRecognitionService,
                    speechSynthesisService: serviceFactory.speechSynthesisService
                )
            }
        }
    }

    // MARK: - Permission Section

    private var permissionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("権限状態")
                .font(.headline)

            Text(viewModel?.permissionStatus ?? "未確認")
                .font(.body)
                .foregroundColor(.secondary)

            Button("権限をリクエスト") {
                viewModel?.requestPermissions()
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel?.permissionStatus.contains("許可されています") == true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Speech Recognition Section

    private var speechRecognitionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("音声認識テスト")
                .font(.headline)

            Text("マイクボタンを押して話してください")
                .font(.caption)
                .foregroundColor(.secondary)

            // 認識結果表示
            VStack(alignment: .leading, spacing: 8) {
                Text("認識結果:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Text(viewModel?.recognizedText.isEmpty == true || viewModel?.recognizedText == nil ? "（まだ認識されていません）" : viewModel?.recognizedText ?? "")
                    .font(.body)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
            }

            // 認識ボタン
            HStack {
                Button(action: {
                    if viewModel?.isRecognizing == true {
                        viewModel?.stopRecognition()
                    } else {
                        viewModel?.startRecognition()
                    }
                }) {
                    HStack {
                        Image(systemName: viewModel?.isRecognizing == true ? "mic.fill" : "mic")
                        Text(viewModel?.isRecognizing == true ? "認識を停止" : "認識を開始")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel?.isRecognizing == true ? .red : .blue)

                if viewModel?.isRecognizing == true {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(0.8)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Speech Synthesis Section

    private var speechSynthesisSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("音声合成テスト")
                .font(.headline)

            Text("テキストを入力して読み上げます")
                .font(.caption)
                .foregroundColor(.secondary)

            // テキスト入力
            TextField("読み上げるテキストを入力", text: $textToSpeak)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            // 読み上げボタン
            HStack(spacing: 12) {
                Button(action: {
                    viewModel?.speakSampleText()
                }) {
                    HStack {
                        Image(systemName: "text.bubble")
                        Text("サンプル読み上げ")
                    }
                }
                .buttonStyle(.bordered)

                Button(action: {
                    if viewModel?.isSpeaking == true {
                        viewModel?.stopSpeaking()
                    } else {
                        viewModel?.speak(textToSpeak)
                    }
                }) {
                    HStack {
                        Image(systemName: viewModel?.isSpeaking == true ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        Text(viewModel?.isSpeaking == true ? "停止" : "読み上げ")
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel?.isSpeaking == true ? .red : .green)

                if viewModel?.isSpeaking == true {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(0.8)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
