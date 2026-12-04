import Foundation
import Testing

@testable import AfterlidCore

@MainActor
struct EngineTests {
    let sleep = FakeSleep()
    let power = FakePower()
    let agents = FakeAgents()
    let events = FakeEvents()

    private func engine() -> Engine {
        Engine(ports: Engine.Ports(sleep: sleep, power: power, agents: agents, events: events), interval: 15)
    }

    @Test func startsReleased() {
        sleep.holding = true
        _ = engine()
        #expect(sleep.holding == false)
    }

    @Test func alwaysModeHoldsAndReappliesEveryTick() {
        let engine = engine()
        engine.set(mode: .always, for: nil, now: start)
        engine.tick(now: start.addingTimeInterval(15))
        #expect(sleep.holding)
        #expect(sleep.holdCalls == 2)
        #expect(events.records.last?.holding == true)
    }

    @Test func timerExpiryReleases() {
        let engine = engine()
        engine.set(mode: .always, for: 60, now: start)
        let record = engine.tick(now: start.addingTimeInterval(60))
        #expect(sleep.holding == false)
        #expect(record.reason == .expired)
    }

    @Test func batteryDropReleasesMidSession() {
        let engine = engine()
        engine.set(mode: .always, for: nil, now: start)
        power.state = .battery(15)
        #expect(engine.tick(now: start.addingTimeInterval(15)).reason == .lowBattery)
        #expect(sleep.holding == false)
    }

    @Test func holdFailureIsRecordedAndReleased() {
        sleep.failHold = true
        let engine = engine()
        let record = engine.tick(now: start)
        engine.set(mode: .always, for: nil, now: start)
        #expect(record.error == nil)
        #expect(engine.lastRecord?.holding == false)
        #expect(engine.lastRecord?.error?.contains("HoldFailed") == true)
        #expect(sleep.holding == false)
    }

    @Test func agentsModeSamplesOnlyWhenSelected() {
        let engine = engine()
        engine.set(mode: .always, for: nil, now: start)
        #expect(agents.sampleCalls == 0)
        engine.set(mode: .agents, for: nil, now: start)
        #expect(agents.sampleCalls == 1)
    }

    @Test func agentsModeHoldsWhileAgentBusy() {
        let engine = engine()
        agents.cpu = [1: 0]
        engine.set(mode: .agents, for: nil, now: start)
        #expect(sleep.holding == false)
        agents.cpu = [1: 3 * second]
        engine.tick(now: start.addingTimeInterval(15))
        #expect(sleep.holding)
    }

    @Test func recordsSleepGapsAndLidState() {
        let engine = engine()
        engine.tick(now: start)
        power.lidClosed = true
        let normal = engine.tick(now: start.addingTimeInterval(15))
        let afterSleep = engine.tick(now: start.addingTimeInterval(15 + 600))
        #expect(normal.gapSeconds == nil)
        #expect(normal.lidClosed)
        #expect(afterSleep.gapSeconds == 600)
    }

    @Test func shutdownReleases() {
        let engine = engine()
        engine.set(mode: .always, for: nil, now: start)
        engine.shutdown()
        #expect(sleep.holding == false)
    }
}
