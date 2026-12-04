import Foundation

public enum Mode: String, CaseIterable, Codable, Sendable {
    case off
    case always
    case agents
}

public enum Thermal: Int, Comparable, Codable, Sendable {
    case nominal
    case fair
    case serious
    case critical

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}

public struct PowerState: Equatable, Codable, Sendable {
    public var batteryPercent: Int?
    public var onAC: Bool
    public var lowPowerMode: Bool
    public var thermal: Thermal

    public init(batteryPercent: Int?, onAC: Bool, lowPowerMode: Bool, thermal: Thermal) {
        self.batteryPercent = batteryPercent
        self.onAC = onAC
        self.lowPowerMode = lowPowerMode
        self.thermal = thermal
    }
}

public struct Limits: Equatable, Sendable {
    public var minBatteryPercent: Int
    public var releaseAtThermal: Thermal
    public var busyCPUFraction: Double
    public var quietPeriod: TimeInterval

    public init(
        minBatteryPercent: Int = 20,
        releaseAtThermal: Thermal = .serious,
        busyCPUFraction: Double = 0.05,
        quietPeriod: TimeInterval = 600
    ) {
        self.minBatteryPercent = minBatteryPercent
        self.releaseAtThermal = releaseAtThermal
        self.busyCPUFraction = busyCPUFraction
        self.quietPeriod = quietPeriod
    }
}

public enum Reason: String, Codable, Sendable {
    case off
    case expired
    case hot
    case lowBattery
    case lowPowerMode
    case agentsIdle
}

public enum Decision: Equatable, Sendable {
    case hold
    case release(Reason)
}
