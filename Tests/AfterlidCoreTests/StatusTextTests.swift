import Foundation
import Testing

@testable import AfterlidCore

struct StatusTextTests {
    @Test func holdWithoutTimer() {
        #expect(StatusText.describe(.hold, mode: .always, expiry: nil) == "Awake, lid can be closed")
    }

    @Test func holdWithTimerNamesTheEndTime() {
        #expect(StatusText.describe(.hold, mode: .always, expiry: start).hasPrefix("Awake until "))
    }

    @Test(arguments: [
        (Reason.off, Mode.off, "Off, Mac sleeps normally"),
        (.expired, .always, "Timer ended, Mac sleeps normally"),
        (.hot, .always, "Too hot, Mac sleeps normally"),
        (.lowBattery, .always, "Battery low, Mac sleeps normally"),
        (.lowPowerMode, .always, "Low Power Mode on, Mac sleeps normally"),
        (.agentsIdle, .agents, "Waiting for an agent to work"),
        (.agentsIdle, .off, "Off, Mac sleeps normally"),
    ])
    func releaseReasons(reason: Reason, mode: Mode, expected: String) {
        #expect(StatusText.describe(.release(reason), mode: mode, expiry: nil) == expected)
    }
}
