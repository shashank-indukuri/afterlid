import Foundation

public enum StatusText {
    public static func describe(_ decision: Decision, mode: Mode, expiry: Date?) -> String {
        switch decision {
        case .hold:
            guard let expiry else { return "Awake, lid can be closed" }
            return "Awake until \(expiry.formatted(date: .omitted, time: .shortened))"
        case .release(let reason):
            return released(reason, mode: mode)
        }
    }

    private static func released(_ reason: Reason, mode: Mode) -> String {
        switch reason {
        case .off: "Off, Mac sleeps normally"
        case .expired: "Timer ended, Mac sleeps normally"
        case .hot: "Too hot, Mac sleeps normally"
        case .lowBattery: "Battery low, Mac sleeps normally"
        case .lowPowerMode: "Low Power Mode on, Mac sleeps normally"
        case .agentsIdle: mode == .agents ? "Waiting for an agent to work" : "Off, Mac sleeps normally"
        }
    }
}
