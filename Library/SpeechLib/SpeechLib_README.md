# SpeechLib

音声処理の汎用ライブラリ。音声認識・音声合成の複数プロバイダー（Apple、Google、Amazon等）を統一的に扱うための抽象化を提供。

## 基本構成

```
SpeechLib/
├── SpeechFactory.swift                      # プロバイダー別実装生成
├── SpeechConstants.swift                    # 共通定数
├── SpeechRecognition/                       # 音声認識
│   ├── SpeechProvider.swift                 # プロバイダーenum
│   ├── SpeechRecognitionProtocol.swift      # サービス抽象化
│   ├── SpeechRecognitionTypes.swift         # 共通型定義
│   └── Apple/
│       └── AppleSpeechRecognition.swift     # Apple実装
└── SpeechSynthesis/                         # 音声合成
    ├── SpeechSynthesisProtocol.swift        # サービス抽象化
    ├── SpeechSynthesisTypes.swift           # 共通型定義
    └── Apple/
        └── AppleSpeechSynthesis.swift       # Apple実装
```

## 使用方法

### DI層での統合

```swift
// DI/ServiceFactory.swift
import SpeechLib

override public var speechRecognitionService: SpeechRecognitionServiceType {
    // 設定に基づいてプロバイダーを選択（認識と合成は独立）
    let provider = SpeechRecognitionProvider.default  // または設定から取得
    return SpeechFactory.createRecognitionService(provider: provider)
}

override public var speechSynthesisService: SpeechSynthesisServiceType {
    let provider = SpeechSynthesisProvider.default  // または設定から取得  
    return SpeechFactory.createSynthesisService(provider: provider)
}
```

### Domain層での利用

```swift
// Domain層では抽象プロトコルのみ依存
import SpeechLib

public actor VoiceService {
    private let recognition: SpeechRecognitionServiceType
    private let synthesis: SpeechSynthesisServiceType
    
    public init(
        recognition: SpeechRecognitionServiceType,
        synthesis: SpeechSynthesisServiceType
    ) {
        self.recognition = recognition
        self.synthesis = synthesis
    }
    
    public func processVoice() async throws {
        let text = try await recognition.recognizeSpeech()
        try await synthesis.speak(text)
    }
}
```

## プロバイダー独立性

**認識と合成で異なるプロバイダーを選択可能:**
```swift
// 例: 認識はGoogle（精度重視）、合成はApple（自然さ重視）
let recognitionService = SpeechFactory.createRecognitionService(provider: .google)
let synthesisService = SpeechFactory.createSynthesisService(provider: .apple)
```

## 新プロバイダーの追加

### 音声認識の場合
1. `SpeechProvider.swift` にenum case追加
2. `SpeechFactory.swift` にswitch case追加
3. `XXXSpeechRecognition.swift` 実装（`SpeechRecognitionServiceType`準拠）

### 音声合成の場合
1. `SpeechProvider.swift` にenum case追加
2. `SpeechFactory.swift` にswitch case追加  
3. `XXXSpeechSynthesis.swift` 実装（`SpeechSynthesisServiceType`準拠）

## 設計原則

- **プロバイダー非依存**: Domain層は特定の音声プロバイダーを知らない
- **独立選択**: 認識と合成で異なるプロバイダーを選択可能
- **Factory注入**: DI層でプロバイダー選択、Domain層で抽象的に利用
- **設定駆動**: 実行時のプロバイダー切り替え可能
- **Actor安全**: すべての音声サービスはActorベース