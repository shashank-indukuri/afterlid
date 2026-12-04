import Foundation
import IOKit
import IOKit.ps
import IOKit.pwr_mgt
import OSLog

@MainActor
public final class PowerEvents {
    // iokit_common_msg values; the C macros are not imported into Swift.
    private static let canSystemSleep: UInt32 = 0xE000_0270
    private static let systemWillSleep: UInt32 = 0xE000_0280
    private static let systemHasPoweredOn: UInt32 = 0xE000_0300

    private let isHolding: () -> Bool
    private let onChange: () -> Void
    private let logger = Logger(subsystem: "app.afterlid", category: "power")
    private var rootPort: io_connect_t = 0
    private var notifier: io_object_t = 0
    private var notifyPort: IONotificationPortRef?

    public init(isHolding: @escaping () -> Bool, onChange: @escaping () -> Void) {
        self.isHolding = isHolding
        self.onChange = onChange
        subscribeToSleep()
        subscribeToPowerSource()
    }

    private func subscribeToSleep() {
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        rootPort = IORegisterForSystemPower(refcon, &notifyPort, sleepCallback, &notifier)
        guard rootPort != 0, let notifyPort else {
            logger.error("IORegisterForSystemPower failed")
            return
        }
        let source = IONotificationPortGetRunLoopSource(notifyPort).takeUnretainedValue()
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
    }

    private func subscribeToPowerSource() {
        let refcon = Unmanaged.passUnretained(self).toOpaque()
        guard let source = IOPSCreateLimitedPowerNotification(powerSourceCallback, refcon)?.takeRetainedValue() else {
            logger.error("IOPSCreateLimitedPowerNotification failed")
            return
        }
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .defaultMode)
    }

    fileprivate func handleSleepMessage(_ message: UInt32, argument: Int) {
        switch message {
        case Self.canSystemSleep where isHolding():
            logger.info("refused a sleep request")
            IOCancelPowerChange(rootPort, argument)
            onChange()
        case Self.canSystemSleep, Self.systemWillSleep:
            IOAllowPowerChange(rootPort, argument)
        case Self.systemHasPoweredOn:
            onChange()
        default:
            break
        }
    }

    fileprivate func handlePowerSourceChange() {
        logger.info("power source changed")
        onChange()
    }
}

private func sleepCallback(
    refcon: UnsafeMutableRawPointer?, _: io_service_t, message: UInt32, argument: UnsafeMutableRawPointer?
) {
    guard let refcon else { return }
    let events = Unmanaged<PowerEvents>.fromOpaque(refcon).takeUnretainedValue()
    let token = Int(bitPattern: argument)
    MainActor.assumeIsolated { events.handleSleepMessage(message, argument: token) }
}

private func powerSourceCallback(refcon: UnsafeMutableRawPointer?) {
    guard let refcon else { return }
    let events = Unmanaged<PowerEvents>.fromOpaque(refcon).takeUnretainedValue()
    MainActor.assumeIsolated { events.handlePowerSourceChange() }
}
