import AfterlidCore
import Darwin
import Foundation

@MainActor
public final class ProcessAgentSampler: AgentSampler {
    public static let defaultNames: Set<String> = ["claude", "Claude", "codex", "Codex", "kiro-cli", "Kiro", "Cursor"]

    // Processes can start between the size query and the fill call.
    private static let spareSlots: Int32 = 64

    private let names: Set<String>

    public init(names: Set<String> = ProcessAgentSampler.defaultNames) {
        self.names = names
    }

    public func sample() -> [Int32: UInt64] {
        let processes = Self.listProcesses()
        let tree = AgentTree.members(of: processes, matching: names)
        var cpu: [Int32: UInt64] = [:]
        for pid in tree {
            if let nanos = Self.cpuNanos(pid) { cpu[pid] = nanos }
        }
        return cpu
    }

    private static func listProcesses() -> [ProcessEntry] {
        let capacity = proc_listallpids(nil, 0) + spareSlots
        guard capacity > spareSlots else { return [] }
        var pids = [pid_t](repeating: 0, count: Int(capacity))
        let count = proc_listallpids(&pids, capacity * Int32(MemoryLayout<pid_t>.size))
        return pids.prefix(Int(max(count, 0))).compactMap(entry)
    }

    private static func entry(_ pid: pid_t) -> ProcessEntry? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        guard pid > 0, proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size else { return nil }
        let name = withUnsafeBytes(of: info.pbi_name) { String(bytes: $0.prefix { $0 != 0 }, encoding: .utf8) }
        return ProcessEntry(pid: pid, parent: Int32(info.pbi_ppid), name: name ?? "")
    }

    private static func cpuNanos(_ pid: pid_t) -> UInt64? {
        var usage = rusage_info_v4()
        let result = withUnsafeMutablePointer(to: &usage) { pointer in
            pointer.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(pid, RUSAGE_INFO_V4, $0) }
        }
        guard result == 0 else { return nil }
        return Timebase.nanos(fromTicks: usage.ri_user_time + usage.ri_system_time)
    }
}

enum Timebase {
    private static let ratio: (numer: UInt64, denom: UInt64) = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return (UInt64(info.numer), UInt64(info.denom))
    }()

    static func nanos(fromTicks ticks: UInt64) -> UInt64 {
        ticks * ratio.numer / ratio.denom
    }
}
