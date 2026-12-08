import Testing

@testable import AfterlidCore

struct LogRotationTests {
    @Test(arguments: [
        (UInt64(0), 2_000_000, false),
        (999_000, 1_000, false),
        (999_000, 1_001, true),
        (1_500_000, 10, true),
        (500, -5, false),
    ])
    func rotatesOnlyWhenTheNextWritePassesOneMegabyte(current: UInt64, adding: Int, expected: Bool) {
        #expect(LogRotation.shouldRotate(currentBytes: current, adding: adding) == expected)
    }
}
