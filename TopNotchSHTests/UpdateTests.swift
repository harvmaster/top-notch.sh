import XCTest
@testable import TopNotchSH

final class IdleCheckTests: XCTestCase {
    private let now = Date()
    private let check = IdleCheck(quietPeriod: 120)

    private func terminal(running: Bool = false, typedSecondsAgo: TimeInterval = 600) -> IdleCheck.Terminal {
        IdleCheck.Terminal(isRunningCommand: running, lastInputAt: now.addingTimeInterval(-typedSecondsAgo))
    }

    func testIdleWhenEveryTerminalIsAtItsPrompt() {
        XCTAssertTrue(check.isIdle(terminals: [terminal(), terminal()], isInUse: false, now: now))
        XCTAssertTrue(check.isIdle(terminals: [], isInUse: false, now: now), "no terminals at all is idle")
    }

    func testARunningCommandAnywhereBlocks() {
        XCTAssertFalse(check.isIdle(terminals: [terminal(), terminal(running: true)], isInUse: false, now: now))
    }

    func testRecentTypingBlocks() {
        XCTAssertFalse(check.isIdle(terminals: [terminal(typedSecondsAgo: 30)], isInUse: false, now: now))
        XCTAssertTrue(check.isIdle(terminals: [terminal(typedSecondsAgo: 121)], isInUse: false, now: now))
    }

    func testAnOpenNotchOrFocusedWindowBlocks() {
        XCTAssertFalse(check.isIdle(terminals: [terminal()], isInUse: true, now: now))
    }
}

final class UpdatePolicyTests: XCTestCase {
    func testPolicyMapsOntoSparkle() {
        XCTAssertTrue(UpdatePolicy.ask.checksAutomatically)
        XCTAssertFalse(UpdatePolicy.ask.downloadsAutomatically)
        XCTAssertTrue(UpdatePolicy.automatic.downloadsAutomatically)
        XCTAssertTrue(UpdatePolicy.whenIdle.downloadsAutomatically)
        XCTAssertFalse(UpdatePolicy.manual.checksAutomatically)
        XCTAssertFalse(UpdatePolicy.manual.downloadsAutomatically)
    }

    func testDefaultsToAskingAboutFullReleases() {
        XCTAssertEqual(AppSettings().updates, UpdateSettings(policy: .ask, includesBetas: false))
    }

    func testBetasAreDownloadedUnlessCheckingManually() {
        for policy in UpdatePolicy.allCases {
            XCTAssertEqual(UpdateSettings(policy: policy, includesBetas: false).downloadsAutomatically, policy.downloadsAutomatically)
            XCTAssertEqual(UpdateSettings(policy: policy, includesBetas: true).downloadsAutomatically, policy != .manual)
        }
    }

    /// CI attaches both feeds, by these names, to every full release.
    func testFeeds() {
        let latest = "https://github.com/harvmaster/top-notch.sh/releases/latest/download/"
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") as? String, latest + "appcast.xml")
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "BetaFeedURL") as? String, latest + "appcast-beta.xml")
    }
}
