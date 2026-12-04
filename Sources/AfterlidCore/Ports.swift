import Foundation

@MainActor
public protocol SleepControl: AnyObject {
    func hold() throws
    func release()
}

@MainActor
public protocol PowerReader: AnyObject {
    func read() -> PowerState
    func isLidClosed() -> Bool
}

@MainActor
public protocol AgentSampler: AnyObject {
    func sample() -> [Int32: UInt64]
}

@MainActor
public protocol EventSink: AnyObject {
    func write(_ record: TickRecord)
}
