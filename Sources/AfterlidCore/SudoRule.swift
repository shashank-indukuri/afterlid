import Foundation

public enum SudoRule {
    public static let path = "/etc/sudoers.d/afterlid"
    public static let pmset = "/usr/bin/pmset"

    public static func isValidUser(_ user: String) -> Bool {
        !user.isEmpty && user.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || "._-".contains($0)) }
    }

    public static func line(for user: String) -> String {
        "\(user) ALL=(root) NOPASSWD: \(pmset) -a disablesleep 0, \(pmset) -a disablesleep 1"
    }

    public static func installCommand(for user: String) -> String? {
        guard isValidUser(user) else { return nil }
        let staged = "$(/usr/bin/mktemp)"
        return [
            "tmp=\(staged)",
            "/usr/bin/printf '%s\\n' '\(line(for: user))' > \"$tmp\"",
            "/usr/sbin/visudo -cf \"$tmp\"",
            "/usr/bin/install -m 0440 -o root -g wheel \"$tmp\" \(path)",
            "/bin/rm -f \"$tmp\"",
        ].joined(separator: " && ")
    }

    public static func appleScript(runningAsAdmin command: String) -> String {
        let escaped = command.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        return "do shell script \"\(escaped)\" with administrator privileges"
    }
}
