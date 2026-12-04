import AfterlidCore
import Foundation
import IOKit

public struct PmsetError: Error, CustomStringConvertible {
    public let status: Int32

    public var description: String {
        "sudo pmset failed (\(status)); choose Enable Lid-Closed Mode in the menu"
    }
}

@MainActor
public final class PmsetSleepControl: SleepControl {
    private let noRoot = IOKitSleepControl()

    public init() {}

    public func hold() throws {
        try noRoot.hold()
        if !Self.sleepDisabled() { try Self.pmset(disableSleep: true) }
    }

    public func release() {
        noRoot.release()
        if Self.sleepDisabled() { try? Self.pmset(disableSleep: false) }
    }

    static func sleepDisabled() -> Bool {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(service) }
        let value = IORegistryEntryCreateCFProperty(service, "SleepDisabled" as CFString, kCFAllocatorDefault, 0)
        return (value?.takeRetainedValue() as? Bool) ?? false
    }

    private static func pmset(disableSleep: Bool) throws {
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/sudo")
        process.arguments = ["-n", "/usr/bin/pmset", "-a", "disablesleep", disableSleep ? "1" : "0"]
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        guard process.terminationStatus == 0, sleepDisabled() == disableSleep else {
            throw PmsetError(status: process.terminationStatus)
        }
    }
}
