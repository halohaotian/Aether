import XCTest
@testable import Aether

// TDD: 得分计算测试
final class ScoreTests: XCTestCase {

    func test_normalShard_noCombo_gives10Points() {
        let score = GameRules.matchScore(gold: false, combo: 0)
        XCTAssertEqual(score, 10)
    }

    func test_goldShard_noCombo_gives50Points() {
        let score = GameRules.matchScore(gold: true, combo: 0)
        XCTAssertEqual(score, 50)
    }

    func test_normalShard_tier1Combo_gives15Points() {
        // 10 * 1.5 = 15
        let score = GameRules.matchScore(gold: false, combo: 3)
        XCTAssertEqual(score, 15)
    }

    func test_normalShard_tier2Combo_gives20Points() {
        // 10 * 2.0 = 20
        let score = GameRules.matchScore(gold: false, combo: 7)
        XCTAssertEqual(score, 20)
    }

    func test_goldShard_tier4Combo_gives250Points() {
        // 50 * 5.0 = 250
        let score = GameRules.matchScore(gold: true, combo: 20)
        XCTAssertEqual(score, 250)
    }
}
