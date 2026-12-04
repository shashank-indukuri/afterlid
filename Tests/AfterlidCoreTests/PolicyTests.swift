import Foundation
import Testing

@testable import AfterlidCore

struct PolicyTests {
    private func decide(
        mode: Mode = .always,
        power: PowerState = .charged,
        expiry: Date? = nil,
        busy: Bool = true
    ) -> Decision {
        Policy.decide(
            PolicyInput(mode: mode, power: power, expiry: expiry, agentsBusy: busy, now: start),
            limits: Limits()
        )
    }

    @Test func holdsWhenAlwaysOnAndSafe() {
        #expect(decide() == .hold)
    }

    @Test func offAlwaysReleases() {
        #expect(decide(mode: .off) == .release(.off))
    }

    @Test(arguments: [start, start.addingTimeInterval(-1)])
    func releasesAtOrAfterExpiry(expiry: Date) {
        #expect(decide(expiry: expiry) == .release(.expired))
    }

    @Test func holdsBeforeExpiry() {
        #expect(decide(expiry: start.addingTimeInterval(1)) == .hold)
    }

    @Test(arguments: [Thermal.serious, .critical])
    func releasesWhenHot(thermal: Thermal) {
        #expect(decide(power: .battery(90, thermal: thermal)) == .release(.hot))
    }

    @Test func holdsWhenWarmButNotHot() {
        #expect(decide(power: .battery(90, thermal: .fair)) == .hold)
    }

    @Test(arguments: [(20, Decision.release(.lowBattery)), (21, .hold), (0, .release(.lowBattery))])
    func batteryFloorIsInclusive(percent: Int, expected: Decision) {
        #expect(decide(power: .battery(percent)) == expected)
    }

    @Test func lowBatteryIgnoredOnAC() {
        let power = PowerState(batteryPercent: 5, onAC: true, lowPowerMode: true, thermal: .nominal)
        #expect(decide(power: power) == .hold)
    }

    @Test func unknownBatteryHolds() {
        let power = PowerState(batteryPercent: nil, onAC: false, lowPowerMode: false, thermal: .nominal)
        #expect(decide(power: power) == .hold)
    }

    @Test func lowPowerModeOnBatteryReleases() {
        #expect(decide(power: .battery(80, lowPower: true)) == .release(.lowPowerMode))
    }

    @Test func agentsModeFollowsActivity() {
        #expect(decide(mode: .agents, busy: true) == .hold)
        #expect(decide(mode: .agents, busy: false) == .release(.agentsIdle))
    }

    @Test func alwaysModeIgnoresActivity() {
        #expect(decide(mode: .always, busy: false) == .hold)
    }

    @Test func safetyBeatsActivity() {
        #expect(decide(mode: .agents, power: .battery(10), busy: true) == .release(.lowBattery))
    }
}
