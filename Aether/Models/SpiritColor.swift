import SwiftUI
import UIKit

// MARK: - 灵体颜色

/// 游戏中三种主颜色。颜色不是装饰，是核心决策维度。
enum SpiritColor: Int, CaseIterable, Codable, Hashable {
    case cyan = 0
    case magenta = 1
    case yellow = 2

    var name: String {
        switch self {
        case .cyan: return "青"
        case .magenta: return "品红"
        case .yellow: return "黄"
        }
    }

    /// SwiftUI 颜色 (UI 渲染用)
    var color: Color {
        switch self {
        case .cyan: return Color(red: 0.0, green: 0.85, blue: 1.0)
        case .magenta: return Color(red: 1.0, green: 0.18, blue: 1.0)
        case .yellow: return Color(red: 1.0, green: 0.84, blue: 0.0)
        }
    }

    /// UIColor (SpriteKit 用)
    var uiColor: UIColor {
        switch self {
        case .cyan: return UIColor(red: 0.0, green: 0.85, blue: 1.0, alpha: 1.0)
        case .magenta: return UIColor(red: 1.0, green: 0.18, blue: 1.0, alpha: 1.0)
        case .yellow: return UIColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        }
    }

    /// 高亮外发光色
    var glowColor: UIColor {
        switch self {
        case .cyan: return UIColor(red: 0.2, green: 0.95, blue: 1.0, alpha: 0.8)
        case .magenta: return UIColor(red: 1.0, green: 0.4, blue: 1.0, alpha: 0.8)
        case .yellow: return UIColor(red: 1.0, green: 0.95, blue: 0.3, alpha: 0.8)
        }
    }
}
