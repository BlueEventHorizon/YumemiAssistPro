//
//  EventHistory.swift
//  イベント履歴を管理する汎用的なジェネリッククラス
//
//  Created by k_terada on 2025/07/03.
//

import Foundation

// MARK: - Read-Only Protocol

/// イベント履歴の読み取り専用インターフェース
public protocol ReadOnlyEventHistory<Event>: Actor {
    associatedtype Event: Sendable

    /// 現在のイベントを取得
    var current: Event? { get async }

    /// 履歴を取得
    /// - Parameter limit: 取得する履歴の最大数（デフォルトは全件）
    /// - Returns: イベントの配列（新しい順）
    func getHistory(limit: Int?) async -> [Event]

    /// 履歴の件数を取得
    var count: Int { get async }

    /// 履歴が空かどうか
    var isEmpty: Bool { get async }

    /// 最新のN件のイベントを取得
    /// - Parameter count: 取得件数
    /// - Returns: 最新のイベント配列
    func latest(_ count: Int) async -> [Event]

    /// 条件に合致するイベントを検索
    /// - Parameter predicate: 検索条件
    /// - Returns: 条件に合致するイベント配列
    func filter(_ predicate: @Sendable (Event) -> Bool) async -> [Event]

    /// 最初に条件に合致するイベントを取得
    /// - Parameter predicate: 検索条件
    /// - Returns: 最初に合致したイベント
    func first(where predicate: @Sendable (Event) -> Bool) async -> Event?
}

/// タイムスタンプ付きイベント履歴の読み取り専用インターフェース
public protocol ReadOnlyTimestampedEventHistory<Event>: ReadOnlyEventHistory where Event: TimestampedEvent {
    /// 指定した時間範囲内のイベントを取得
    /// - Parameters:
    ///   - from: 開始時刻
    ///   - to: 終了時刻
    /// - Returns: 時間範囲内のイベント配列
    func getEvents(from: Date, to: Date) async -> [Event]

    /// 最新のイベントの時刻を取得
    var latestTimestamp: Date? { get async }

    /// 最古のイベントの時刻を取得
    var oldestTimestamp: Date? { get async }

    /// 統計情報を取得
    /// - Returns: 統計情報
    func getStatistics() async -> EventHistory<Event>.TimeRangeStatistics
}

// MARK: - Implementation

/// イベント履歴を管理する汎用的なクラス
/// - Note: タイムスタンプを持つ任意の型のイベントを管理可能
public actor EventHistory<Event> where Event: Sendable {
    // MARK: - Properties

    /// イベント履歴
    private var events: [Event] = []

    /// 履歴の最大保持数
    private let maxCount: Int

    /// 現在のイベント
    private var _current: Event?

    // MARK: - Initializer

    /// EventHistoryの初期化
    /// - Parameter maxCount: 履歴の最大保持数（デフォルト50）
    public init(maxCount: Int = 50) {
        self.maxCount = maxCount
    }

    // MARK: - Public Methods

    /// 新しいイベントを追加
    /// - Parameter event: 追加するイベント
    public func add(_ event: Event) {
        // 履歴の先頭に追加（最新が最初）
        events.insert(event, at: 0)

        // 現在のイベントを更新
        _current = event

        // 最大数を超えた場合は古いものを削除
        if events.count > maxCount {
            events = Array(events.prefix(maxCount))
        }
    }

    /// 現在のイベントを取得
    public var current: Event? {
        _current
    }

    /// 履歴を取得
    /// - Parameter limit: 取得する履歴の最大数（デフォルトは全件）
    /// - Returns: イベントの配列（新しい順）
    public func getHistory(limit: Int? = nil) -> [Event] {
        if let limit {
            return Array(events.prefix(limit))
        }
        return events
    }

    /// 履歴をクリア
    public func clear() {
        events.removeAll()
        _current = nil
    }

    /// 現在のイベントのみクリア（履歴は保持）
    public func clearCurrent() {
        _current = nil
    }

    /// 履歴の件数を取得
    public var count: Int {
        events.count
    }

    /// 履歴が空かどうか
    public var isEmpty: Bool {
        events.isEmpty
    }
}

// MARK: - Timestamped Events Support

/// タイムスタンプを持つイベントのプロトコル
public protocol TimestampedEvent: Sendable {
    var timestamp: Date { get }
}

public extension EventHistory where Event: TimestampedEvent {
    /// 指定した時間範囲内のイベントを取得
    /// - Parameters:
    ///   - from: 開始時刻
    ///   - to: 終了時刻
    /// - Returns: 時間範囲内のイベント配列
    func getEvents(from: Date, to: Date) -> [Event] {
        events.filter { event in
            event.timestamp >= from && event.timestamp <= to
        }
    }

    /// 指定した期間より古いイベントを削除
    /// - Parameter olderThan: この時刻より古いイベントを削除
    func removeOldEvents(olderThan date: Date) {
        events = events.filter { event in
            event.timestamp >= date
        }

        // 現在のイベントも古い場合はクリア
        if let currentEvent = _current, currentEvent.timestamp < date {
            _current = nil
        }
    }

    /// 最新のイベントの時刻を取得
    var latestTimestamp: Date? {
        events.first?.timestamp
    }

    /// 最古のイベントの時刻を取得
    var oldestTimestamp: Date? {
        events.last?.timestamp
    }
}

// MARK: - Statistics Support

public extension EventHistory where Event: TimestampedEvent {
    /// 時間範囲ごとのイベント統計
    struct TimeRangeStatistics {
        public let totalCount: Int
        public let timeRange: DateInterval?
        public let averageInterval: TimeInterval?

        public init(totalCount: Int, timeRange: DateInterval?, averageInterval: TimeInterval?) {
            self.totalCount = totalCount
            self.timeRange = timeRange
            self.averageInterval = averageInterval
        }
    }

    /// 統計情報を取得
    /// - Returns: 統計情報
    func getStatistics() -> TimeRangeStatistics {
        guard !events.isEmpty else {
            return TimeRangeStatistics(totalCount: 0, timeRange: nil, averageInterval: nil)
        }

        let sortedEvents = events.sorted { $0.timestamp < $1.timestamp }
        let firstTimestamp = sortedEvents.first?.timestamp
        let lastTimestamp = sortedEvents.last?.timestamp

        var timeRange: DateInterval?
        var averageInterval: TimeInterval?

        if let first = firstTimestamp, let last = lastTimestamp {
            timeRange = DateInterval(start: first, end: last)

            if events.count > 1 {
                let totalDuration = last.timeIntervalSince(first)
                averageInterval = totalDuration / Double(events.count - 1)
            }
        }

        return TimeRangeStatistics(
            totalCount: events.count,
            timeRange: timeRange,
            averageInterval: averageInterval
        )
    }
}

// MARK: - Convenience Extensions

public extension EventHistory {
    /// 最新のN件のイベントを取得
    /// - Parameter count: 取得件数
    /// - Returns: 最新のイベント配列
    func latest(_ count: Int) -> [Event] {
        Array(events.prefix(count))
    }

    /// 条件に合致するイベントを検索
    /// - Parameter predicate: 検索条件
    /// - Returns: 条件に合致するイベント配列
    func filter(_ predicate: @Sendable (Event) -> Bool) -> [Event] {
        events.filter(predicate)
    }

    /// 最初に条件に合致するイベントを取得
    /// - Parameter predicate: 検索条件
    /// - Returns: 最初に合致したイベント
    func first(where predicate: @Sendable (Event) -> Bool) -> Event? {
        events.first(where: predicate)
    }
}

// MARK: - Protocol Conformance

extension EventHistory: ReadOnlyEventHistory {
    // プロトコルの要求はすべて既存の実装で満たされている
}

extension EventHistory: ReadOnlyTimestampedEventHistory where Event: TimestampedEvent {
    // プロトコルの要求はすべて既存の実装で満たされている
}
