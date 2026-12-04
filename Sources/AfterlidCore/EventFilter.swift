import Foundation

public enum EventFilter {
    public static let heartbeat: TimeInterval = 300

    public static func isWorthLogging(_ record: TickRecord, lastLogged: TickRecord?) -> Bool {
        guard let last = lastLogged else { return true }
        if record.gapSeconds != nil || record.error != nil { return true }
        if record.holding != last.holding || record.reason != last.reason { return true }
        if record.mode != last.mode || record.lidClosed != last.lidClosed { return true }
        if record.power.onAC != last.power.onAC { return true }
        return record.time.timeIntervalSince(last.time) >= heartbeat
    }
}
