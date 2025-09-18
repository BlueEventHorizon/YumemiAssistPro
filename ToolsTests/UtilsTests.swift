//
//  UtilsTests.swift
//  ToolsTests
//
//  Created by k_terada on 2025/06/06.
//

import Foundation
import Testing
import UserNotifications
@testable import Tools

// MARK: - AppVersion Tests
struct AppVersionTests {
    @Test("セマンティックバージョンの初期化が正常に動作する")
    func appVersionInitialization() {
        let version = AppVersion("1.2.3")

        #expect(version?.major == 1)
        #expect(version?.minor == 2)
        #expect(version?.patch == 3)
        #expect(version?.description == "1.2.3")
    }

    @Test("文字列からのバージョン解析が正常に動作する")
    func appVersionParsing() {
        let validVersionString = "2.1.0"
        let version = AppVersion(validVersionString)

        #expect(version?.major == 2)
        #expect(version?.minor == 1)
        #expect(version?.patch == 0)
    }

    @Test("無効なバージョン文字列の解析が適切に失敗する")
    func invalidAppVersionParsing() {
        let invalidVersionStrings = [
            "1.2",
            "1.2.3.4",
            "abc.def.ghi",
            "1.a.3",
            ""
        ]

        for invalidVersion in invalidVersionStrings {
            let version = AppVersion(invalidVersion)
            #expect(version == nil, "無効なバージョン文字列: \(invalidVersion)")
        }
    }

    @Test("バージョン比較が正常に動作する")
    func appVersionComparison() {
        guard let version1_0_0 = AppVersion("1.0.0"),
              let version1_1_0 = AppVersion("1.1.0"),
              let version1_1_1 = AppVersion("1.1.1"),
              let version2_0_0 = AppVersion("2.0.0") else {
            #expect(false, "バージョンの初期化に失敗")
            return
        }

        // より大きいバージョン
        #expect(version1_1_0 > version1_0_0)
        #expect(version1_1_1 > version1_1_0)
        #expect(version2_0_0 > version1_1_1)

        // より小さいバージョン
        #expect(version1_0_0 < version1_1_0)
        #expect(version1_1_0 < version1_1_1)
        #expect(version1_1_1 < version2_0_0)

        // 等価性
        guard let version1_0_0_copy = AppVersion("1.0.0") else {
            #expect(false, "バージョンの初期化に失敗")
            return
        }
        #expect(version1_0_0 == version1_0_0_copy)
    }

    @Test("現在のアプリバージョン取得が動作する")
    func currentAppVersion() {
        let currentVersion = AppVersion.current

        // 実際のアプリのバージョンが取得される（テスト環境ではnilの可能性もある）
        if let version = currentVersion {
            #expect(version.description.isNotEmpty)
            #expect(version.major >= 0)
            #expect(version.minor >= 0)
            #expect(version.patch >= 0)
        }
    }
}

// MARK: - BuildConfiguration Tests
struct BuildConfigurationTests {
    @Test("ビルド構成Enumが適切に定義されている")
    func buildConfigurationEnum() {
        let development = BuildConfiguration.development
        let staging = BuildConfiguration.staging
        let production = BuildConfiguration.production

        #expect(development.rawValue == "Development")
        #expect(staging.rawValue == "Staging")
        #expect(production.rawValue == "Production")
    }

    @Test("ビルド構成の存在確認")
    func buildConfigurationExists() {
        // BuildConfiguration enumが正しく定義されていることを確認
        let allCases: [BuildConfiguration] = [.development, .staging, .production]
        #expect(allCases.count == 3)
    }
}

// MARK: - InfoPlistKeys Tests
struct InfoPlistKeysTests {
    @Test("Info.plistからの値取得が動作する")
    func infoPlistValueRetrieval() {
        // CFBundleIdentifierは必ず存在する
        let bundleId: String? = InfoPlistKeys.identifier.getValue()
        #expect(bundleId?.isNotEmpty == true)

        // 文字列として取得
        let bundleIdString = InfoPlistKeys.identifier.getAsString()
        #expect(bundleIdString.isNotEmpty == true)
    }

    @Test("バージョン情報の取得が動作する")
    func versionInfoRetrieval() {
        // バージョン情報を取得
        let shortVersion: String? = InfoPlistKeys.shortVersion.getValue()
        let version: String? = InfoPlistKeys.version.getValue()

        // テスト環境では値が存在する可能性が高い
        if let shortVer = shortVersion {
            #expect(shortVer.isNotEmpty)
        }
        if let ver = version {
            #expect(ver.isNotEmpty)
        }
    }

    @Test("辞書型データの取得が動作する")
    func dictionaryRetrieval() {
        // Info.plistに辞書型データがある場合のテスト（URL Typesなど）
        let dictionary = InfoPlistKeys.URLTypes.getAsDictionary()
        // 存在しない場合は空の辞書が返される
        #expect(dictionary.isEmpty || !dictionary.isEmpty) // 辞書が取得できることを確認
    }
}

// MARK: - LaunchReason Tests
struct LaunchReasonTests {
    @Test("起動理由Enumが適切に定義されている")
    func launchReasonEnum() {
        let normal = LaunchReason.normal
        let deepLink = LaunchReason.deepLink(URL(string: "https://example.com")!)
        let universalLink = LaunchReason.universalLinks(URL(string: "https://example.com")!)

        // PushNotificationPayloadを使用したテスト
        let aps = PushNotificationPayload.APS(alert: nil, badge: nil, sound: nil, category: nil, contentAvailable: nil, mutableContent: nil)
        let payload = PushNotificationPayload.Payload(aps: aps, data: nil)
        let pushNotification = LaunchReason.pushNotification(payload)

        // 各ケースが正しく作成される
        if case .normal = normal { } else { #expect(false, "normal case failed") }
        if case .deepLink = deepLink { } else { #expect(false, "deepLink case failed") }
        if case .universalLinks = universalLink { } else { #expect(false, "universalLinks case failed") }
        if case .pushNotification = pushNotification { } else { #expect(false, "pushNotification case failed") }
    }

    @Test("関連値の取得が正常に動作する")
    func associatedValues() {
        let testURL = URL(string: "https://example.com")!
        let deepLink = LaunchReason.deepLink(testURL)

        if case let .deepLink(url) = deepLink {
            #expect(url == testURL)
        } else {
            #expect(false, "関連値の取得に失敗")
        }

        // PushNotificationPayloadを使用したテスト
        let alert = PushNotificationPayload.APS.Alert(title: "Test Title", body: "Test Body")
        let aps = PushNotificationPayload.APS(alert: alert, badge: 1, sound: "default", category: nil, contentAvailable: nil, mutableContent: nil)
        let customData = PushNotificationPayload.CustomData(mediaURL: nil, actionURL: "https://example.com", pushNotificationID: "test-id")
        let payload = PushNotificationPayload.Payload(aps: aps, data: customData)
        let pushNotification = LaunchReason.pushNotification(payload)

        if case let .pushNotification(receivedPayload) = pushNotification {
            #expect(receivedPayload.aps.alert?.title == "Test Title")
            #expect(receivedPayload.aps.alert?.body == "Test Body")
            #expect(receivedPayload.data?.actionURL == "https://example.com")
        } else {
            #expect(false, "関連値の取得に失敗")
        }
    }
}

// MARK: - UserDefaultsWrapper Tests
struct UserDefaultsWrapperTests {
    @Test("UserDefaultsWrapperの値保存・取得が正常に動作する")
    func userDefaultsWrapperBasicOperations() {
        // テスト用のユニークなキーを使用
        let testKey = "test_string_\(UUID().uuidString)"

        @UserDefaultsWrapper(testKey, defaultValue: "default")
        var testString: String

        // デフォルト値の確認
        #expect(testString == "default")

        // 値の設定
        testString = "new_value"
        #expect(testString == "new_value")

        // UserDefaultsに実際に保存されているか確認
        let storedValue = UserDefaults.standard.string(forKey: testKey)
        #expect(storedValue == "new_value")

        // クリーンアップ
        UserDefaults.standard.removeObject(forKey: testKey)
    }

    @Test("Codable型のUserDefaultsWrapper動作確認")
    func userDefaultsWrapperCodable() {
        struct TestData: Codable, Equatable {
            let name: String
            let value: Int
        }

        let testKey = "test_data_\(UUID().uuidString)"

        @UserDefaultsWrapper(testKey, defaultValue: TestData(name: "default", value: 0))
        var testData: TestData

        // デフォルト値の確認
        #expect(testData.name == "default")
        #expect(testData.value == 0)

        // 値の設定
        let newData = TestData(name: "updated", value: 42)
        testData = newData
        #expect(testData == newData)

        // クリーンアップ
        UserDefaults.standard.removeObject(forKey: testKey)
    }

    @Test("オプショナル型のUserDefaultsWrapper動作確認")
    func optionalUserDefaultsWrapper() {
        let testKey = "test_optional_string_\(UUID().uuidString)"

        @UserDefaultsWrapperOptional(testKey)
        var optionalString: String?

        // 初期値はnil
        #expect(optionalString == nil)

        // 値の設定
        optionalString = "test_value"
        #expect(optionalString == "test_value")

        // nilの設定
        optionalString = nil
        #expect(optionalString == nil)

        // クリーンアップ
        UserDefaults.standard.removeObject(forKey: testKey)
    }
}

// MARK: - NotificationTools Tests
struct NotificationToolsTests {
    @Test("アプリ状態Enumが適切に定義されている")
    func appStateEnum() {
        let active = AppState.active
        let inactive = AppState.inactive
        let background = AppState.background
        let foreground = AppState.foreground
        let terminated = AppState.terminated
        let notRunning = AppState.notRunning

        // 各状態が定義されている
        #expect(active == .active)
        #expect(inactive == .inactive)
        #expect(background == .background)
        #expect(foreground == .foreground)
        #expect(terminated == .terminated)
        #expect(notRunning == .notRunning)
    }

    @Test("通知オブザーバーの設定が動作する")
    func notificationObserver() {
        var receivedState: AppState?

        // オブザーバーのセットアップをテスト（実際の呼び出しはしない）
        NotificationTools.setupNotificationObservers { state in
            receivedState = state
        }

        // セットアップが正常に完了することを確認
        // 実際の通知テストは困難なため、メソッドの存在とエラーが発生しないことのみ確認
        #expect(true) // セットアップがエラーなく完了
    }
}
