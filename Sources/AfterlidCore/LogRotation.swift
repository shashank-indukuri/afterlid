import Foundation

public enum LogRotation {
    public static let maxBytes: UInt64 = 1_000_000

    public static func shouldRotate(currentBytes: UInt64, adding: Int) -> Bool {
        currentBytes > 0 && currentBytes + UInt64(max(adding, 0)) > maxBytes
    }
}
