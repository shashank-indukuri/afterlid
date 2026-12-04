import Foundation

public struct PolicyInput: Sendable {
    public var mode: Mode
    public var power: PowerState
    public var expiry: Date?
    public var agentsBusy: Bool
    public var now: Date

    public init(mode: Mode, power: PowerState, expiry: Date?, agentsBusy: Bool, now: Date) {
        self.mode = mode
        self.power = power
        self.expiry = expiry
        self.agentsBusy = agentsBusy
        self.now = now
    }
}

public enum Policy {
    public static func decide(_ input: PolicyInput, limits: Limits) -> Decision {
        if input.mode == .off { return .release(.off) }
        if let expiry = input.expiry, input.now >= expiry { return .release(.expired) }
        if input.power.thermal >= limits.releaseAtThermal { return .release(.hot) }
        if !input.power.onAC, let percent = input.power.batteryPercent, percent <= limits.minBatteryPercent {
            return .release(.lowBattery)
        }
        if !input.power.onAC, input.power.lowPowerMode { return .release(.lowPowerMode) }
        if input.mode == .agents, !input.agentsBusy { return .release(.agentsIdle) }
        return .hold
    }
}
