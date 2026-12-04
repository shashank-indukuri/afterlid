import Testing

@testable import AfterlidCore

struct SudoRuleTests {
    @Test func ruleAllowsOnlyTheTwoPmsetCommands() {
        #expect(
            SudoRule.line(for: "ada")
                == "ada ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1"
        )
    }

    @Test(arguments: ["ada", "ada.lovelace", "ada_l-2"])
    func acceptsNormalUserNames(user: String) {
        #expect(SudoRule.isValidUser(user))
    }

    @Test(arguments: ["", "ada lovelace", "ada'; rm -rf /", "ada\"", "root ALL=(ALL)", "adá", "$(id)"])
    func rejectsAnythingThatCouldEscapeTheRule(user: String) {
        #expect(SudoRule.isValidUser(user) == false)
        #expect(SudoRule.installCommand(for: user) == nil)
    }

    @Test func installValidatesBeforeInstallingAsRootOwnedReadOnly() throws {
        let command = try #require(SudoRule.installCommand(for: "ada"))
        let steps = command.components(separatedBy: " && ")
        #expect(steps.count == 5)
        #expect(steps[2] == "/usr/sbin/visudo -cf \"$tmp\"")
        #expect(steps[3] == "/usr/bin/install -m 0440 -o root -g wheel \"$tmp\" /etc/sudoers.d/afterlid")
    }

    @Test func appleScriptEscapesQuotesAndBackslashes() {
        #expect(
            SudoRule.appleScript(runningAsAdmin: #"echo "a\b""#)
                == #"do shell script "echo \"a\\b\"" with administrator privileges"#
        )
    }
}
