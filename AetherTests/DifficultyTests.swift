import XCTest
@testable import Aether

// TDD: 难度曲线测试
final class DifficultyTests: XCTestCase {

    func test_speedAtStart_isBaseSpeed() {
        XCTAssertEqual(GameRules.shardSpeed(elapsedTime: 0), 60, accuracy: 0.01)
    }

    func test_speedIncreases_overTime() {
        let t10 = GameRules.shardSpeed(elapsedTime: 10)
        let t20 = GameRules.shardSpeed(elapsedTime: 20)
        XCTAssertGreaterThan(t10, 60)
        XCTAssertGreaterThan(t20, t10)
    }

    func test_speed_capsAtMax() {
        let veryLong = GameRules.shardSpeed(elapsedTime: 10000)
        XCTAssertLessThanOrEqual(veryLong, 200)
    }

    func test_spawnInterval_decreases_overTime() {
        let s0 = GameRules.spawnInterval(elapsedTime: 0)
        let s60 = GameRules.spawnInterval(elapsedTime: 60)
        XCTAssertGreaterThan(s0, s60)
    }

    func test_spawnInterval_floorsAtMin() {
        let veryLong = GameRules.spawnInterval(elapsedTime: 10000)
        XCTAssertGreaterThanOrEqual(veryLong, 0.6)
    }
}
