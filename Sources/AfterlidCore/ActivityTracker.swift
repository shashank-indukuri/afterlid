import Foundation

public struct ActivityTracker: Sendable {
    public let busyCPUFraction: Double
    public let quietPeriod: TimeInterval
    public private(set) var lastBusy: Date?
    public private(set) var lastCPUFraction: Double = 0
    private var previous: [Int32: UInt64] = [:]
    private var previousTime: Date?

    public init(busyCPUFraction: Double, quietPeriod: TimeInterval) {
        self.busyCPUFraction = busyCPUFraction
        self.quietPeriod = quietPeriod
    }

    public mutating func update(cpuNanosByPID: [Int32: UInt64], at now: Date) -> Bool {
        defer {
            previous = cpuNanosByPID
            previousTime = now
        }
        if let previousTime, now > previousTime {
            lastCPUFraction = Self.cpuFraction(
                old: previous, new: cpuNanosByPID, seconds: now.timeIntervalSince(previousTime))
            if lastCPUFraction >= busyCPUFraction { lastBusy = now }
        }
        guard let lastBusy else { return false }
        return now.timeIntervalSince(lastBusy) < quietPeriod
    }

    static func cpuFraction(old: [Int32: UInt64], new: [Int32: UInt64], seconds: TimeInterval) -> Double {
        let used = new.reduce(UInt64(0)) { total, entry in
            guard let before = old[entry.key], entry.value > before else { return total }
            return total + (entry.value - before)
        }
        return Double(used) / (seconds * nanosPerSecond)
    }

    static let nanosPerSecond: Double = 1_000_000_000
}
