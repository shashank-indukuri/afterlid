import Testing

@testable import AfterlidCore

struct IconStateTests {
    @Test(arguments: [Mode.off, .always, .agents])
    func sleepingMoonWhenNotHolding(mode: Mode) {
        #expect(IconState.symbol(holding: false, mode: mode, agentCPUFraction: 1) == "moon.zzz")
    }

    @Test func starsWhileHoldingInAlwaysMode() {
        #expect(IconState.symbol(holding: true, mode: .always, agentCPUFraction: 0) == "moon.stars.fill")
    }

    @Test(arguments: [(0.0, "moon.fill"), (0.049, "moon.fill"), (0.05, "moon.stars.fill"), (2.0, "moon.stars.fill")])
    func agentModeShowsStarsOnlyWhileAgentsWork(cpu: Double, symbol: String) {
        #expect(IconState.symbol(holding: true, mode: .agents, agentCPUFraction: cpu) == symbol)
    }
}
