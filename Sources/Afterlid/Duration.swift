import Foundation

enum Duration: Int, CaseIterable, Identifiable {
    case oneHour = 1
    case fourHours = 4
    case eightHours = 8
    case noLimit = 0

    private static let secondsPerHour: TimeInterval = 3_600

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .oneHour: "1 hour"
        case .noLimit: "No limit"
        default: "\(rawValue) hours"
        }
    }

    var seconds: TimeInterval? {
        self == .noLimit ? nil : TimeInterval(rawValue) * Self.secondsPerHour
    }
}
