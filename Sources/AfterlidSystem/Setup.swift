import AfterlidCore
import Foundation
import ServiceManagement

@MainActor
public enum Setup {
    public static let loginAgent = SMAppService.agent(plistName: "app.afterlid.plist")

    public static func lidClosedModeReady() -> Bool {
        run("/usr/bin/sudo", ["-n", "-l", SudoRule.pmset, "-a", "disablesleep", "0"]) == 0
    }

    public static func enableLidClosedMode() -> Bool {
        guard let command = SudoRule.installCommand(for: NSUserName()) else { return false }
        return run("/usr/bin/osascript", ["-e", SudoRule.appleScript(runningAsAdmin: command)]) == 0
            && lidClosedModeReady()
    }

    public static var opensAtLogin: Bool { loginAgent.status == .enabled }

    public static func setOpensAtLogin(_ enabled: Bool) throws {
        if enabled { try loginAgent.register() } else { try loginAgent.unregister() }
    }

    private static func run(_ path: String, _ arguments: [String]) -> Int32 {
        let process = Process()
        process.executableURL = URL(filePath: path)
        process.arguments = arguments
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
        } catch {
            return -1
        }
        process.waitUntilExit()
        return process.terminationStatus
    }
}
