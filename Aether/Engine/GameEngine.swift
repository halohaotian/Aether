import Foundation

/// 游戏引擎 — 纯状态机，无渲染无 UI
/// 单测覆盖此类的所有行为
final class GameEngine {

    // 状态
    private(set) var score: Int = 0
    private(set) var combo: Int = 0
    private(set) var maxCombo: Int = 0
    private(set) var lives: Int = 3
    private(set) var absorbed: Int = 0
    private(set) var isGameOver: Bool = false
    private(set) var isInvincible: Bool = false

    /// 当前灵体颜色
    private(set) var spiritColor: SpiritColor = .cyan

    /// 剩余无敌时间
    private var invincibilityRemaining: TimeInterval = 0

    /// 无敌持续时间
    let invincibilityDuration: TimeInterval = 0.6

    init() {}

    /// 设置灵体颜色
    func setSpirit(_ color: SpiritColor) {
        spiritColor = color
    }

    /// 一次吸收事件
    func absorbShard(color: SpiritColor, gold: Bool) {
        guard !isGameOver else { return }

        let matched = GameRules.isMatch(spirit: spiritColor, shard: color, gold: gold)

        if matched {
            // 成功
            absorbed += 1
            combo += 1
            if combo > maxCombo { maxCombo = combo }
            score += GameRules.matchScore(gold: gold, combo: combo)
        } else {
            // 失败 — 检查无敌
            guard !isInvincible else { return }
            lives -= 1
            combo = 0
            isInvincible = true
            invincibilityRemaining = invincibilityDuration
            if lives <= 0 {
                isGameOver = true
            }
        }
    }

    /// 推进游戏时间 — 用于倒计时无敌帧
    func advanceInvincibility(by dt: TimeInterval) {
        guard isInvincible else { return }
        invincibilityRemaining -= dt
        if invincibilityRemaining <= 0 {
            isInvincible = false
            invincibilityRemaining = 0
        }
    }

    /// 重新开始
    func restart() {
        score = 0
        combo = 0
        maxCombo = 0
        lives = 3
        absorbed = 0
        isGameOver = false
        isInvincible = false
        invincibilityRemaining = 0
        spiritColor = .cyan
    }
}
