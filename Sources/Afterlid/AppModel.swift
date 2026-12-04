import AfterlidCore
import AfterlidSystem
import AppKit
import Observation

@MainActor
@Observable
final class AppModel {
    static let tickInterval: TimeInterval = 15

    private(set) var mode: Mode = .off
    private(set) var duration: Duration = .fourHours
    private(set) var status = StatusText.describe(.release(.off), mode: .off, expiry: nil)
    private(set) var holding = false
    private(set) var icon = IconState.off
    private(set) var lidClosedModeReady = Setup.lidClosedModeReady()
    private(set) var opensAtLogin = Setup.opensAtLogin

    @ObservationIgnored private let engine: Engine
    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var powerEvents: PowerEvents?

    init() {
        SingleInstance.exitIfAlreadyRunning()
        engine = Engine(
            ports: Engine.Ports(
                sleep: PmsetSleepControl(),
                power: SystemPowerReader(),
                agents: ProcessAgentSampler(),
                events: JSONLEventLog()
            ),
            interval: Self.tickInterval
        )
        timer = Timer.scheduledTimer(withTimeInterval: Self.tickInterval, repeats: true) { _ in
            MainActor.assumeIsolated { [weak self] in self?.tick() }
        }
        powerEvents = PowerEvents(
            isHolding: { [weak self] in self?.holding ?? false },
            onChange: { [weak self] in self?.tick() }
        )
        observers.append(
            NotificationCenter.default.addObserver(
                forName: NSApplication.willTerminateNotification, object: nil, queue: .main
            ) { _ in
                MainActor.assumeIsolated { [weak self] in self?.engine.shutdown() }
            })
    }

    func select(mode: Mode) {
        self.mode = mode
        engine.set(mode: mode, for: duration.seconds, now: .now)
        refresh()
    }

    func select(duration: Duration) {
        self.duration = duration
        select(mode: mode)
    }

    func enableLidClosedMode() {
        lidClosedModeReady = Setup.enableLidClosedMode()
        tick()
    }

    func setOpensAtLogin(_ enabled: Bool) {
        try? Setup.setOpensAtLogin(enabled)
        opensAtLogin = Setup.opensAtLogin
    }

    func quit() {
        NSApp.terminate(nil)
    }

    func openLog() {
        NSWorkspace.shared.activateFileViewerSelecting([JSONLEventLog.defaultURL])
    }

    private func tick() {
        engine.tick(now: .now)
        refresh()
    }

    private func refresh() {
        holding = engine.lastRecord?.holding ?? false
        status =
            engine.lastRecord?.error == nil
            ? StatusText.describe(engine.decision, mode: engine.mode, expiry: engine.expiry)
            : "Lid-closed mode needs setup"
        icon = IconState.symbol(
            holding: holding, mode: engine.mode, agentCPUFraction: engine.lastRecord?.agentCPUFraction ?? 0)
    }
}
