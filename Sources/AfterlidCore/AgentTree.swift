import Foundation

public struct ProcessEntry: Equatable, Sendable {
    public let pid: Int32
    public let parent: Int32
    public let name: String

    public init(pid: Int32, parent: Int32, name: String) {
        self.pid = pid
        self.parent = parent
        self.name = name
    }
}

public enum AgentTree {
    public static func members(of processes: [ProcessEntry], matching names: Set<String>) -> Set<Int32> {
        let children = Dictionary(grouping: processes, by: \.parent).mapValues { $0.map(\.pid) }
        var found: Set<Int32> = []
        var pending = processes.filter { names.contains($0.name) }.map(\.pid)
        while let pid = pending.popLast() {
            guard found.insert(pid).inserted else { continue }
            pending.append(contentsOf: children[pid] ?? [])
        }
        return found
    }
}
