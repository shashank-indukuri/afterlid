import Foundation
import Testing

@testable import AfterlidCore

struct ActivityTrackerTests {
    private var activity = ActivityTracker(busyCPUFraction: 0.05, quietPeriod: 600)

    private mutating func busy(_ cpu: UInt64, after seconds: TimeInterval) -> Bool {
        activity.update(cpuNanosByPID: [1: cpu], at: start.addingTimeInterval(seconds))
    }

    @Test mutating func firstSampleIsNotBusy() {
        let result = busy(100 * second, after: 0)
        #expect(result == false)
    }

    @Test mutating func busyWhenCPUAboveThreshold() {
        _ = busy(0, after: 0)
        let result = busy(2 * second, after: 10)
        #expect(result)
        #expect(abs(activity.lastCPUFraction - 0.2) < 0.0001)
    }

    @Test mutating func idleBelowThreshold() {
        _ = busy(0, after: 0)
        let result = busy(second / 100, after: 10)
        #expect(result == false)
    }

    @Test mutating func staysBusyThroughQuietPeriodThenReleases() {
        _ = busy(0, after: 0)
        _ = busy(5 * second, after: 10)
        let justBefore = busy(5 * second, after: 609)
        let atEnd = busy(5 * second, after: 610)
        #expect(justBefore)
        #expect(atEnd == false)
    }

    @Test func sumsAcrossProcessesAndIgnoresNewOrRestartedOnes() {
        let fraction = ActivityTracker.cpuFraction(
            old: [1: 10 * second, 2: 10 * second, 3: 50 * second],
            new: [1: 11 * second, 2: 12 * second, 3: 1 * second, 4: 99 * second],
            seconds: 10
        )
        #expect(abs(fraction - 0.3) < 0.0001)
    }

    @Test mutating func clockNotMovingDoesNotCount() {
        _ = busy(0, after: 0)
        let result = busy(9 * second, after: 0)
        #expect(result == false)
    }
}
