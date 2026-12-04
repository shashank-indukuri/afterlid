import Foundation
import Testing

@testable import AfterlidCore

struct EventFilterTests {
    private let base = TickRecord(
        time: start, mode: .always, holding: true, reason: nil, lidClosed: false,
        power: .charged, agentCPUFraction: 0, gapSeconds: nil, error: nil
    )

    private func later(_ seconds: TimeInterval, _ change: (inout TickRecord) -> Void = { _ in }) -> TickRecord {
        var record = base
        record.time = start.addingTimeInterval(seconds)
        change(&record)
        return record
    }

    @Test func firstRecordIsLogged() {
        #expect(EventFilter.isWorthLogging(base, lastLogged: nil))
    }

    @Test func unchangedTickIsSkipped() {
        #expect(EventFilter.isWorthLogging(later(15), lastLogged: base) == false)
    }

    @Test func heartbeatIsLogged() {
        #expect(EventFilter.isWorthLogging(later(EventFilter.heartbeat), lastLogged: base))
    }

    @Test(
        arguments: [
            { (record: inout TickRecord) in record.holding = false },
            { $0.reason = .hot },
            { $0.mode = .agents },
            { $0.lidClosed = true },
            { $0.power.onAC = false },
            { $0.gapSeconds = 120 },
            { $0.error = "x" },
        ] as [@Sendable (inout TickRecord) -> Void])
    func changesAreLogged(change: @Sendable (inout TickRecord) -> Void) {
        #expect(EventFilter.isWorthLogging(later(15, change), lastLogged: base))
    }
}
