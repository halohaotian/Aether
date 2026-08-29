import Foundation

/// 连击等级 — 影响分数倍率
enum ComboTier: Int, Equatable {
    case base = 0
    case tier1 = 1
    case tier2 = 2
    case tier3 = 3
    case tier4 = 4

    var multiplier: Double {
        switch self {
        case .base: return 1.0
        case .tier1: return 1.5
        case .tier2: return 2.0
        case .tier3: return 3.0
        case .tier4: return 5.0
        }
    }
}

/// 纯函数游戏规则 — 所有测试覆盖
enum GameRules {

    /// 颜色匹配规则
    /// - Parameters:
    ///   - spirit: 灵体当前颜色
    ///   - shard: 碎片颜色
    ///   - gold: 碎片是否为金色(通配)
    static func isMatch(spirit: SpiritColor, shard: SpiritColor, gold: Bool = false) -> Bool {
        if gold { return true }
        return spirit == shard
    }

    /// 连击 → 倍率
    static func comboMultiplier(for combo: Int) -> Double {
        comboTier(for: combo).multiplier
    }

    /// 连击 → 等级
    static func comboTier(for combo: Int) -> ComboTier {
        if combo >= 15 { return .tier4 }
        if combo >= 10 { return .tier3 }
        if combo >= 5 { return .tier2 }
        if combo >= 3 { return .tier1 }
        return .base
    }

    /// 一次匹配成功时的得分
    /// - Parameters:
    ///   - gold: 是否金色碎片
    ///   - combo: 当前连击数 (匹配后已自增的值)
    static func matchScore(gold: Bool, combo: Int) -> Int {
        let base = gold ? 50 : 10
        return Int(Double(base) * comboMultiplier(for: combo))
    }

    /// 难度曲线: 经过的秒数 → 碎片速度 (pt/s)
    /// 初始 60,每 10 秒 +8,上限 200
    static func shardSpeed(elapsedTime: TimeInterval) -> CGFloat {
        min(60 + CGFloat(elapsedTime / 10) * 8, 200)
    }

    /// 难度曲线: 经过的秒数 → 碎片生成间隔 (秒)
    /// 初始 2.0,每过 1 秒减少 0.012,下限 0.6
    static func spawnInterval(elapsedTime: TimeInterval) -> TimeInterval {
        max(2.0 - elapsedTime * 0.012, 0.6)
    }
}
