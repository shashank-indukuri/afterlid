import AfterlidCore
import Foundation
import OSLog

@MainActor
public final class JSONLEventLog: EventSink {
    public static var defaultURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appending(path: "Library/Logs/Afterlid/events.jsonl")
    }

    private let url: URL
    private let encoder: JSONEncoder
    private let logger = Logger(subsystem: "app.afterlid", category: "events")
    private var lastLogged: TickRecord?

    public init(url: URL = JSONLEventLog.defaultURL) {
        self.url = url
        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
    }

    public func write(_ record: TickRecord) {
        guard EventFilter.isWorthLogging(record, lastLogged: lastLogged) else { return }
        do {
            try append(try encoder.encode(record) + Data("\n".utf8))
            lastLogged = record
        } catch {
            logger.error("event log write failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func append(_ data: Data) throws {
        let manager = FileManager.default
        let size = (try? manager.attributesOfItem(atPath: url.path)[.size] as? UInt64) ?? 0
        if LogRotation.shouldRotate(currentBytes: size, adding: data.count) {
            let previous = url.deletingPathExtension().appendingPathExtension("1.jsonl")
            try? manager.removeItem(at: previous)
            try manager.moveItem(at: url, to: previous)
        }
        if !manager.fileExists(atPath: url.path) {
            try manager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            manager.createFile(atPath: url.path, contents: nil, attributes: [.posixPermissions: 0o600])
        }
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        try handle.seekToEnd()
        try handle.write(contentsOf: data)
    }
}
