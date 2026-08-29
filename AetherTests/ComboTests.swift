import XCTest
@testable import Aether

// TDD: 连击倍率测试
final class ComboTests: XCTestCase {

    func test_baseCombo_returns1x() {
        XCTAssertEqual(GameRules.comboMultiplier(for: 0), 1.0)
        XCTAssertEqual(GameRules.comboMultiplier(for: 1), 1.0)
        XCTAssertEqual(GameRules.comboMultiplier(for: 2), 1.0)
    }

    func test_tier1Combo_returns1_5x() {
        XCTAssertEqual(GameRules.comboMultiplier(for: 3), 1.5)
        XCTAssertEqual(GameRules.comboMultiplier(for: 4), 1.5)
    }

    func test_tier2Combo_returns2x() {
        XCTAssertEqual(GameRules.comboMultiplier(for: 5), 2.0)
        XCTAssertEqual(GameRules.comboMultiplier(for: 9), 2.0)
    }

    func test_tier3Combo_returns3x() {
        XCTAssertEqual(GameRules.comboMultiplier(for: 10), 3.0)
        XCTAssertEqual(GameRules.comboMultiplier(for: 14), 3.0)
    }

    func test_tier4Combo_returns5x() {
        XCTAssertEqual(GameRules.comboMultiplier(for: 15), 5.0)
        XCTAssertEqual(GameRules.comboMultiplier(for: 100), 5.0)
    }

    func test_boundaryValues() {
        XCTAssertEqual(GameRules.comboTier(for: 0), .base)
        XCTAssertEqual(GameRules.comboTier(for: 2), .base)
        XCTAssertEqual(GameRules.comboTier(for: 3), .tier1)
        XCTAssertEqual(GameRules.comboTier(for: 4), .tier1)
        XCTAssertEqual(GameRules.comboTier(for: 5), .tier2)
        XCTAssertEqual(GameRules.comboTier(for: 9), .tier2)
        XCTAssertEqual(GameRules.comboTier(for: 10), .tier3)
        XCTAssertEqual(GameRules.comboTier(for: 14), .tier3)
        XCTAssertEqual(GameRules.comboTier(for: 15), .tier4)
    }
}
