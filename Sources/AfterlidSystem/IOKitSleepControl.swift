import AfterlidCore
import Foundation
import IOKit
import IOKit.pwr_mgt

public struct IOKitError: Error, CustomStringConvertible {
    public let call: String
    public let code: kern_return_t

    public var description: String { "\(call) failed: " + String(format: "0x%08x", UInt32(bitPattern: code)) }
}

@MainActor
public final class IOKitSleepControl: SleepControl {
    // Undocumented IOPMrootDomain selector; 1 makes the kernel ignore lid-close sleep. No root needed.
    private static let setClamshellSleepState: UInt32 = 12

    private var assertion: IOPMAssertionID = 0
    private var connection: io_connect_t = 0

    public init() {}

    public func hold() throws {
        if assertion == 0 {
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Afterlid is keeping this Mac awake" as CFString,
                &assertion
            )
            guard result == kIOReturnSuccess else {
                throw IOKitError(call: "IOPMAssertionCreateWithName", code: result)
            }
        }
        // Re-applied on every tick: power-source changes reset the flag on Apple Silicon.
        try setClamshellSleep(disabled: true)
    }

    public func release() {
        if assertion != 0 {
            IOPMAssertionRelease(assertion)
            assertion = 0
        }
        try? setClamshellSleep(disabled: false)
    }

    private func setClamshellSleep(disabled: Bool) throws {
        let port = try openRootDomain()
        var value: UInt64 = disabled ? 1 : 0
        let result = IOConnectCallScalarMethod(port, Self.setClamshellSleepState, &value, 1, nil, nil)
        guard result == kIOReturnSuccess else { throw IOKitError(call: "IOConnectCallScalarMethod", code: result) }
    }

    private func openRootDomain() throws -> io_connect_t {
        if connection != 0 { return connection }
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(service) }
        let result = IOServiceOpen(service, mach_task_self_, 0, &connection)
        guard result == KERN_SUCCESS else { throw IOKitError(call: "IOServiceOpen", code: result) }
        return connection
    }
}
