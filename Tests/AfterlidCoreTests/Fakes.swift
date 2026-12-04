import Foundation

@testable import AfterlidCore

struct HoldFailed: Error {}

@MainActor
final class FakeSleep: SleepControl {
    var holding = false
    var holdCalls = 0
    var failHold = false

    func hold() throws {
        holdCalls += 1
        if failHold { throw HoldFailed() }
        holding = true
    }

    func release() { holding = false }
}

@MainActor
final class FakePower: PowerReader {
    var state = PowerState.charged
    var lidClosed = false

    func read() -> PowerState { state }
    func isLidClosed() -> Bool { lidClosed }
}

@MainActor
final class FakeAgents: AgentSampler {
    var cpu: [Int32: UInt64] = [:]
    var sampleCalls = 0

    func sample() -> [Int32: UInt64] {
        sampleCalls += 1
        return cpu
    }
}

@MainActor
final class FakeEvents: EventSink {
    var records: [TickRecord] = []
    func write(_ record: TickRecord) { records.append(record) }
}

extension PowerState {
    static let charged = PowerState(batteryPercent: 100, onAC: true, lowPowerMode: false, thermal: .nominal)

    static func battery(_ percent: Int, lowPower: Bool = false, thermal: Thermal = .nominal) -> PowerState {
        PowerState(batteryPercent: percent, onAC: false, lowPowerMode: lowPower, thermal: thermal)
    }
}

let start = Date(timeIntervalSinceReferenceDate: 0)
let second = UInt64(ActivityTracker.nanosPerSecond)
