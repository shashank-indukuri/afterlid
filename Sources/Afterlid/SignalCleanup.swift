import AppKit
import Dispatch

@MainActor
enum SignalCleanup {
    private static var sources: [DispatchSourceSignal] = []

    static func install() {
        for signo in [SIGTERM, SIGINT, SIGHUP] {
            signal(signo, SIG_IGN)
            let source = DispatchSource.makeSignalSource(signal: signo, queue: .main)
            source.setEventHandler { NSApp.terminate(nil) }
            source.resume()
            sources.append(source)
        }
    }
}
