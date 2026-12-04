import Testing

@testable import AfterlidCore

struct AgentTreeTests {
    private let processes = [
        ProcessEntry(pid: 1, parent: 0, name: "launchd"),
        ProcessEntry(pid: 10, parent: 1, name: "claude"),
        ProcessEntry(pid: 11, parent: 10, name: "zsh"),
        ProcessEntry(pid: 12, parent: 11, name: "swift-build"),
        ProcessEntry(pid: 20, parent: 1, name: "Safari"),
        ProcessEntry(pid: 21, parent: 20, name: "WebContent"),
    ]

    @Test func includesAgentAndAllDescendants() {
        #expect(AgentTree.members(of: processes, matching: ["claude"]) == [10, 11, 12])
    }

    @Test func emptyWhenNoAgentRuns() {
        #expect(AgentTree.members(of: processes, matching: ["codex"]).isEmpty)
    }

    @Test func nestedAgentsAreCountedOnce() {
        let nested = processes + [ProcessEntry(pid: 13, parent: 12, name: "claude")]
        #expect(AgentTree.members(of: nested, matching: ["claude"]) == [10, 11, 12, 13])
    }

    @Test func survivesParentCycles() {
        let cycle = [ProcessEntry(pid: 5, parent: 6, name: "codex"), ProcessEntry(pid: 6, parent: 5, name: "sh")]
        #expect(AgentTree.members(of: cycle, matching: ["codex"]) == [5, 6])
    }
}
