import Foundation

@MainActor
public final class Engine {
    public struct Ports {
        let sleep: SleepControl
        let power: PowerReader
        let agents: AgentSampler
        let events: EventSink

        public init(sleep: SleepControl, power: PowerReader, agents: AgentSampler, events: EventSink) {
            self.sleep = sleep
            self.power = power
            self.agents = agents
            self.events = events
        }
    }

    static let missedTicksBeforeGap: TimeInterval = 3

    public private(set) var mode: Mode = .off
    public private(set) var expiry: Date?
    public private(set) var decision: Decision = .release(.off)
    public private(set) var lastRecord: TickRecord?

    private let ports: Ports
    private let limits: Limits
    private let interval: TimeInterval
    private var tracker: ActivityTracker
    private var lastTick: Date?

    public init(ports: Ports, limits: Limits = Limits(), interval: TimeInterval = 15) {
        self.ports = ports
        self.limits = limits
        self.interval = interval
        tracker = ActivityTracker(busyCPUFraction: limits.busyCPUFraction, quietPeriod: limits.quietPeriod)
        ports.sleep.release()
    }

    public func set(mode: Mode, for duration: TimeInterval?, now: Date) {
        self.mode = mode
        expiry = duration.map { now.addingTimeInterval($0) }
        tick(now: now)
    }

    @discardableResult
    public func tick(now: Date) -> TickRecord {
        let power = ports.power.read()
        let busy = tracker.update(cpuNanosByPID: mode == .agents ? ports.agents.sample() : [:], at: now)
        let input = PolicyInput(mode: mode, power: power, expiry: expiry, agentsBusy: busy, now: now)
        decision = Policy.decide(input, limits: limits)
        let error = apply(decision)
        let record = TickRecord(
            time: now,
            mode: mode,
            holding: decision == .hold && error == nil,
            reason: reason(of: decision),
            lidClosed: ports.power.isLidClosed(),
            power: power,
            agentCPUFraction: tracker.lastCPUFraction,
            gapSeconds: gap(since: lastTick, now: now),
            error: error
        )
        lastTick = now
        lastRecord = record
        ports.events.write(record)
        return record
    }

    public func shutdown() {
        ports.sleep.release()
    }

    private func apply(_ decision: Decision) -> String? {
        guard decision == .hold else {
            ports.sleep.release()
            return nil
        }
        do {
            try ports.sleep.hold()
            return nil
        } catch {
            ports.sleep.release()
            return String(describing: error)
        }
    }

    private func reason(of decision: Decision) -> Reason? {
        if case .release(let reason) = decision { return reason }
        return nil
    }

    private func gap(since last: Date?, now: Date) -> Double? {
        guard let last else { return nil }
        let elapsed = now.timeIntervalSince(last)
        return elapsed > interval * Self.missedTicksBeforeGap ? elapsed : nil
    }
}
