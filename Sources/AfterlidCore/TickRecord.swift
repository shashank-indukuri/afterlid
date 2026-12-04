import Foundation

public struct TickRecord: Codable, Equatable, Sendable {
    public var time: Date
    public var mode: Mode
    public var holding: Bool
    public var reason: Reason?
    public var lidClosed: Bool
    public var power: PowerState
    public var agentCPUFraction: Double
    public var gapSeconds: Double?
    public var error: String?
}
