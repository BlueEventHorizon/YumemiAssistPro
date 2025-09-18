//
//  BwLogger.swift
//  TemplateApp
//
//  Created by k_terada on 2025/07/31.
//

import Foundation
import OSLog

// ------------------------------------------------------------------------------------------
// MARK: - BwLogger
// ------------------------------------------------------------------------------------------

public class BwLogger {
    public enum Level: String, Codable, CaseIterable {
        case log
        case debug
        case info
        case warning
        case error
        case fault
    }

    private let logger: Logger
    private static let semaphore = DispatchSemaphore(value: 1)

    public init(category: String) {
        logger = Logger.default(category: category)
    }

    private func generateMessage(
        _ message: Any,
        function: StaticString,
        file: StaticString,
        line: Int,
        prefix: String = "",
        instance: Any? = nil,
        thread: Bool = false
    ) -> String {
        let fileName = URL(fileURLWithPath: "\(file)").lastPathComponent

        let message = (message as? String) ?? String(describing: message)

        let objectName: String = if let instance {
            "\(String(describing: type(of: instance))):\(function)"
        } else {
            "\(function)"
        }

        if thread {
            return "\(addSeparator(prefix)) [\(timestamp())]\(addSeparator(message)) - [\(threadName)] [\(objectName)] \(fileName):\(line))"
        } else {
            return "\(addSeparator(prefix)) [\(timestamp())]\(addSeparator(message)) - [\(objectName)] \(fileName):\(line))"
        }
    }

    /// stringが空でなければstringの前にspacerを追加する
    private func addSeparator(_ string: String, prefix: String = " ") -> String {
        guard !string.isEmpty else { return "" }

        return "\(prefix)\(string)"
    }

    /// タイムスタンプを生成
    private func timestamp(_ format: String = "MM/dd HH:mm:ss.SSS") -> String {
        DateFormatter(dateFormat: format, timeZone: .current).string(from: Date())
    }

    /// スレッド名を取得する
    private var threadName: String {
        if Thread.isMainThread {
            return "main"
        }
        if let threadName = Thread.current.name, !threadName.isEmpty {
            return threadName
        }
        if let threadName = String(validatingCString: __dispatch_queue_get_label(nil)), !threadName.isEmpty {
            return threadName
        }
        return Thread.current.description
    }
}

// ------------------------------------------------------------------------------------------
// MARK: - extension BwLogger
// ------------------------------------------------------------------------------------------

public extension BwLogger {
    /// 汎用
    func log(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = false) {
        let message = generateMessage(message, function: function, file: file, line: line, instance: instance, thread: thread)
        logger.log("\(message), privacy: .public")
    }

    func trace(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = false) {
        let message = generateMessage(message, function: function, file: file, line: line, instance: instance, thread: thread)
        logger.log("\(message), privacy: .public")
    }

    /// 情報表示
    func info(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = false) {
        let message = generateMessage(message, function: function, file: file, line: line, instance: instance, thread: thread)
        logger.info("\(message), privacy: .public")
    }

    /// デバッグ情報
    func debug(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = true) {
        let message = generateMessage(message, function: function, file: file, line: line, instance: instance, thread: thread)
        logger.debug("\(message), privacy: .public")
    }

    /// 警告
    func warning(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = true) {
        let message = generateMessage(message, function: function, file: file, line: line, prefix: "⚠️", instance: instance, thread: thread)
        logger.warning("\(message), privacy: .public")
    }

    /// エラー
    func error(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line, thread: Bool = true) {
        let message = generateMessage(message, function: function, file: file, line: line, prefix: "❌", instance: instance, thread: thread)
        logger.error("\(message), privacy: .public")
    }

    /// 致命的なエラー
    func fault(_ message: Any, instance: Any? = nil, function: StaticString = #function, file: StaticString = #fileID, line: Int = #line) { let message = generateMessage(message, function: function, file: file, line: line, prefix: "🔥", instance: instance)
        logger.fault("\(message), privacy: .public")
    }
}

public extension DateFormatter {
    convenience init(dateFormat: String, timeZone: TimeZone? = .current) {
        self.init()

        calendar = Calendar(identifier: .gregorian)
        locale = Locale(identifier: "en_US_POSIX")
        self.timeZone = timeZone
        self.dateFormat = dateFormat
    }
}
