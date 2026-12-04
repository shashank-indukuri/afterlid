import Foundation

public enum IconState {
    public static let off = "moon.zzz"
    public static let holding = "moon.stars.fill"
    public static let waitingForAgents = "moon.fill"

    public static func symbol(holding: Bool, mode: Mode, agentCPUFraction: Double) -> String {
        guard holding else { return off }
        if mode == .agents, agentCPUFraction < Limits().busyCPUFraction { return waitingForAgents }
        return Self.holding
    }
}
