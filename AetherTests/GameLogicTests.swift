import XCTest
@testable import Aether

// TDD: 颜色匹配规则测试
final class ColorMatchingTests: XCTestCase {

    func test_match_whenSpiritColorEqualsShardColor_returnsTrue() {
        XCTAssertTrue(GameRules.isMatch(spirit: .cyan, shard: .cyan))
        XCTAssertTrue(GameRules.isMatch(spirit: .magenta, shard: .magenta))
        XCTAssertTrue(GameRules.isMatch(spirit: .yellow, shard: .yellow))
    }

    func test_mismatch_whenSpiritColorDiffersFromShardColor_returnsFalse() {
        XCTAssertFalse(GameRules.isMatch(spirit: .cyan, shard: .magenta))
        XCTAssertFalse(GameRules.isMatch(spirit: .magenta, shard: .yellow))
        XCTAssertFalse(GameRules.isMatch(spirit: .yellow, shard: .cyan))
    }

    func test_goldShard_alwaysMatchesAnySpiritColor() {
        for color in SpiritColor.allCases {
            XCTAssertTrue(GameRules.isMatch(spirit: color, shard: .cyan, gold: true),
                          "Gold should match when spirit is \(color)")
            XCTAssertTrue(GameRules.isMatch(spirit: color, shard: .magenta, gold: true),
                          "Gold should match when spirit is \(color)")
            XCTAssertTrue(GameRules.isMatch(spirit: color, shard: .yellow, gold: true),
                          "Gold should match when spirit is \(color)")
        }
    }
}
