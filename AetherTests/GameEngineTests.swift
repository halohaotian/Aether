import XCTest
@testable import Aether

// TDD: 游戏引擎状态机测试
final class GameEngineTests: XCTestCase {

    func test_newGame_startsWithCleanState() {
        let engine = GameEngine()
        XCTAssertEqual(engine.score, 0)
        XCTAssertEqual(engine.combo, 0)
        XCTAssertEqual(engine.lives, 3)
        XCTAssertEqual(engine.absorbed, 0)
        XCTAssertFalse(engine.isGameOver)
    }

    func test_successfulAbsorb_incrementsScoreComboAbsorbed() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .cyan, gold: false)
        XCTAssertEqual(engine.score, 10)
        XCTAssertEqual(engine.combo, 1)
        XCTAssertEqual(engine.absorbed, 1)
    }

    func test_goldAbsorb_givesCorrectScore() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .magenta, gold: true)
        XCTAssertEqual(engine.score, 50)
    }

    func test_colorMismatch_decrementsLives_resetsCombo() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .magenta, gold: false)
        XCTAssertEqual(engine.lives, 2)
        XCTAssertEqual(engine.combo, 0)
    }

    func test_colorMismatch_atZeroLives_endsGame() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .magenta, gold: false) // 2 lives, 开启无敌
        engine.advanceInvincibility(by: 1.0)              // 等待无敌结束
        engine.absorbShard(color: .yellow, gold: false)  // 1 life
        engine.advanceInvincibility(by: 1.0)
        engine.absorbShard(color: .magenta, gold: false) // game over
        XCTAssertTrue(engine.isGameOver)
    }

    func test_comboMultiplier_appliesToScore() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        for _ in 0..<5 {
            engine.absorbShard(color: .cyan, gold: false)
        }
        // 第6次吸收时,combo = 6 (tier2 = 2x)
        engine.absorbShard(color: .cyan, gold: false)
        // 得分累加: combo 1,2 → 10,10 (base)
        // combo 3,4 → 15,15 (tier1 = 1.5x)
        // combo 5,6 → 20,20 (tier2 = 2x)
        // 总计 = 90
        XCTAssertEqual(engine.combo, 6)
        XCTAssertEqual(engine.score, 90)
    }

    func test_combo_resetsOnMismatch() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        for _ in 0..<3 {
            engine.absorbShard(color: .cyan, gold: false)
        }
        XCTAssertEqual(engine.combo, 3)
        engine.absorbShard(color: .magenta, gold: false)
        XCTAssertEqual(engine.combo, 0)
    }

    func test_maxCombo_tracksHighestCombo() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        for _ in 0..<5 {
            engine.absorbShard(color: .cyan, gold: false)
        }
        XCTAssertEqual(engine.maxCombo, 5)
    }

    func test_invincibility_preventsLifeLoss() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .magenta, gold: false)
        XCTAssertEqual(engine.lives, 2)
        // 立即再次受击，应被无敌帧阻挡
        engine.absorbShard(color: .yellow, gold: false)
        XCTAssertEqual(engine.lives, 2)
    }

    func test_invincibility_wearsOffAfterDuration() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .magenta, gold: false)
        XCTAssertTrue(engine.isInvincible)
        // 模拟无敌时间过去
        engine.advanceInvincibility(by: 1.0)
        XCTAssertFalse(engine.isInvincible)
    }

    func test_restart_resetsAllStats() {
        let engine = GameEngine()
        engine.setSpirit(.cyan)
        engine.absorbShard(color: .cyan, gold: false)
        engine.restart()
        XCTAssertEqual(engine.score, 0)
        XCTAssertEqual(engine.combo, 0)
        XCTAssertEqual(engine.lives, 3)
        XCTAssertEqual(engine.absorbed, 0)
        XCTAssertEqual(engine.maxCombo, 0)
        XCTAssertFalse(engine.isGameOver)
    }
}
