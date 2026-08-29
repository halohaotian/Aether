import Foundation
import SwiftUI
import UIKit

/// 游戏统计
struct GameStats: Codable {
    var highScore: Int = 0
    var totalGames: Int = 0
    var totalScore: Int = 0
    var bestCombo: Int = 0
    var totalAbsorbed: Int = 0

    var averageScore: Double {
        totalGames > 0 ? Double(totalScore) / Double(totalGames) : 0
    }
}

/// 成就
struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var isUnlocked: Bool
    var progress: Double
    let target: Double

    var progressText: String {
        "\(Int(progress))/\(Int(target))"
    }
}

/// 灵体皮肤
struct SpiritSkin: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let description: String
    let unlockRequirement: String
    var isUnlocked: Bool
    let primaryColorHex: String
    let secondaryColorHex: String

    var primaryColor: UIColor {
        UIColor(hex: primaryColorHex) ?? .cyan
    }
}

extension UIColor {
    convenience init?(hex: String) {
        var hexStr = hex
        if hexStr.hasPrefix("#") { hexStr.removeFirst() }
        guard let hexVal = UInt32(hexStr, radix: 16) else { return nil }
        let r = CGFloat((hexVal >> 16) & 0xFF) / 255.0
        let g = CGFloat((hexVal >> 8) & 0xFF) / 255.0
        let b = CGFloat(hexVal & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}

/// 全局数据存储
final class GameDataStore: ObservableObject {
    static let shared = GameDataStore()

    @Published var stats: GameStats
    @Published var achievements: [Achievement]
    @Published var skins: [SpiritSkin]
    @Published var selectedSkinId: String
    @Published var soundEnabled: Bool
    @Published var hapticsEnabled: Bool

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let stats = "aether_stats"
        static let achievements = "aether_achievements"
        static let skins = "aether_skins"
        static let selectedSkin = "aether_selected_skin"
        static let sound = "aether_sound"
        static let haptics = "aether_haptics"
    }

    init() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: Keys.stats),
           let decoded = try? decoder.decode(GameStats.self, from: data) {
            self.stats = decoded
        } else {
            self.stats = GameStats()
        }

        if let data = UserDefaults.standard.data(forKey: Keys.achievements),
           let decoded = try? decoder.decode([Achievement].self, from: data) {
            self.achievements = decoded
        } else {
            self.achievements = Achievement.defaultAchievements
        }

        if let data = UserDefaults.standard.data(forKey: Keys.skins),
           let decoded = try? decoder.decode([SpiritSkin].self, from: data) {
            self.skins = decoded
        } else {
            self.skins = SpiritSkin.defaultSkins
        }

        self.selectedSkinId = UserDefaults.standard.string(forKey: Keys.selectedSkin) ?? "classic"
        self.soundEnabled = UserDefaults.standard.object(forKey: Keys.sound) as? Bool ?? true
        self.hapticsEnabled = UserDefaults.standard.object(forKey: Keys.haptics) as? Bool ?? true
    }

    func recordGameEnd(score: Int, maxCombo: Int, absorbed: Int) {
        stats.totalGames += 1
        stats.totalScore += score
        stats.totalAbsorbed += absorbed
        if score > stats.highScore { stats.highScore = score }
        if maxCombo > stats.bestCombo { stats.bestCombo = maxCombo }
        saveStats()
        updateAchievements(score: score, combo: maxCombo, absorbed: absorbed)
    }

    private func saveStats() {
        if let data = try? JSONEncoder().encode(stats) {
            defaults.set(data, forKey: Keys.stats)
        }
    }

    private func updateAchievements(score: Int, combo: Int, absorbed: Int) {
        for i in achievements.indices {
            let a = achievements[i]
            switch a.id {
            case "first_game":
                achievements[i].progress = Double(stats.totalGames)
                achievements[i].isUnlocked = stats.totalGames >= 1
            case "score_100":
                achievements[i].progress = max(a.progress, Double(stats.highScore))
                achievements[i].isUnlocked = stats.highScore >= 100
            case "score_500":
                achievements[i].progress = max(a.progress, Double(stats.highScore))
                achievements[i].isUnlocked = stats.highScore >= 500
            case "score_1000":
                achievements[i].progress = max(a.progress, Double(stats.highScore))
                achievements[i].isUnlocked = stats.highScore >= 1000
            case "combo_10":
                achievements[i].progress = max(a.progress, Double(stats.bestCombo))
                achievements[i].isUnlocked = stats.bestCombo >= 10
            case "combo_25":
                achievements[i].progress = max(a.progress, Double(stats.bestCombo))
                achievements[i].isUnlocked = stats.bestCombo >= 25
            case "absorb_100":
                achievements[i].progress = Double(stats.totalAbsorbed)
                achievements[i].isUnlocked = stats.totalAbsorbed >= 100
            case "absorb_500":
                achievements[i].progress = Double(stats.totalAbsorbed)
                achievements[i].isUnlocked = stats.totalAbsorbed >= 500
            case "games_10":
                achievements[i].progress = Double(stats.totalGames)
                achievements[i].isUnlocked = stats.totalGames >= 10
            default:
                break
            }
        }
        if let data = try? JSONEncoder().encode(achievements) {
            defaults.set(data, forKey: Keys.achievements)
        }
        checkSkinUnlocks()
    }

    private func checkSkinUnlocks() {
        for i in skins.indices {
            let s = skins[i]
            if s.isUnlocked { continue }
            switch s.id {
            case "emerald": skins[i].isUnlocked = stats.highScore >= 200
            case "crimson": skins[i].isUnlocked = stats.bestCombo >= 10
            case "galaxy": skins[i].isUnlocked = stats.totalGames >= 10
            case "phoenix": skins[i].isUnlocked = stats.highScore >= 500
            default: break
            }
        }
        if let data = try? JSONEncoder().encode(skins) {
            defaults.set(data, forKey: Keys.skins)
        }
    }

    func selectSkin(_ id: String) {
        if let skin = skins.first(where: { $0.id == id }), skin.isUnlocked {
            selectedSkinId = id
            defaults.set(selectedSkinId, forKey: Keys.selectedSkin)
        }
    }

    func saveSettings() {
        defaults.set(soundEnabled, forKey: Keys.sound)
        defaults.set(hapticsEnabled, forKey: Keys.haptics)
    }
}

extension Achievement {
    static let defaultAchievements: [Achievement] = [
        Achievement(id: "first_game", title: "初入以太", description: "完成第一局游戏", icon: "sparkles", isUnlocked: false, progress: 0, target: 1),
        Achievement(id: "score_100", title: "色彩学徒", description: "单局得分达到 100", icon: "star.fill", isUnlocked: false, progress: 0, target: 100),
        Achievement(id: "score_500", title: "色彩大师", description: "单局得分达到 500", icon: "rosette", isUnlocked: false, progress: 0, target: 500),
        Achievement(id: "score_1000", title: "以太传说", description: "单局得分达到 1000", icon: "crown.fill", isUnlocked: false, progress: 0, target: 1000),
        Achievement(id: "combo_10", title: "连击新星", description: "达成 10 连击", icon: "bolt.fill", isUnlocked: false, progress: 0, target: 10),
        Achievement(id: "combo_25", title: "连击风暴", description: "达成 25 连击", icon: "tornado", isUnlocked: false, progress: 0, target: 25),
        Achievement(id: "absorb_100", title: "收集者", description: "累计吸收 100 个碎片", icon: "circle.hexagongrid.fill", isUnlocked: false, progress: 0, target: 100),
        Achievement(id: "absorb_500", title: "碎片猎人", description: "累计吸收 500 个碎片", icon: "circle.hexagongrid.fill", isUnlocked: false, progress: 0, target: 500),
        Achievement(id: "games_10", title: "坚持不懈", description: "游玩 10 局游戏", icon: "flame.fill", isUnlocked: false, progress: 0, target: 10),
    ]
}

extension SpiritSkin {
    static let defaultSkins: [SpiritSkin] = [
        SpiritSkin(id: "classic", name: "经典", description: "原始以太灵体", unlockRequirement: "默认解锁", isUnlocked: true, primaryColorHex: "00D9FF", secondaryColorHex: "FF2DFF"),
        SpiritSkin(id: "emerald", name: "翡翠", description: "翠绿色能量体", unlockRequirement: "最高分达 200", isUnlocked: false, primaryColorHex: "00FF88", secondaryColorHex: "00D9FF"),
        SpiritSkin(id: "crimson", name: "赤焰", description: "燃烧的红色灵体", unlockRequirement: "连击达 10", isUnlocked: false, primaryColorHex: "FF4444", secondaryColorHex: "FFB800"),
        SpiritSkin(id: "galaxy", name: "星河", description: "宇宙深处的灵体", unlockRequirement: "游玩 10 局", isUnlocked: false, primaryColorHex: "9D4EDD", secondaryColorHex: "00D9FF"),
        SpiritSkin(id: "phoenix", name: "凤凰", description: "传说中的不死灵体", unlockRequirement: "最高分达 500", isUnlocked: false, primaryColorHex: "FF6B00", secondaryColorHex: "FFD600"),
    ]
}
