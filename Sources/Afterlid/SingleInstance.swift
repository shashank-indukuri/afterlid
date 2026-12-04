import AppKit

enum SingleInstance {
    // A second copy would reset disablesleep on start and fight the first over the hold.
    static func exitIfAlreadyRunning() {
        let me = ProcessInfo.processInfo.processIdentifier
        let others = NSRunningApplication.runningApplications(withBundleIdentifier: "app.afterlid")
            .filter { $0.processIdentifier != me }
        guard let running = others.first else { return }
        running.activate()
        exit(0)
    }
}
