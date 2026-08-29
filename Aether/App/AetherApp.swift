import SwiftUI

@main
struct AetherApp: App {
    @StateObject private var dataStore = GameDataStore.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(dataStore)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
                .onOpenURL { url in
                    DeepLinkHandler.shared.handle(url: url)
                }
                .environmentObject(DeepLinkHandler.shared)
        }
    }
}

/// Deep Link 处理 - 用于自动化测试
/// 支持的 URL 格式:
///   aether://menu              - 主菜单
///   aether://stats             - 统计
///   aether://achievements      - 成就
///   aether://skins             - 皮肤
///   aether://settings          - 设置
///   aether://play              - 玩游戏
///   aether://tutorial          - 教程
///   aether://gameover?score=N&combo=N - 模拟游戏结束
@MainActor
final class DeepLinkHandler: ObservableObject {
    static let shared = DeepLinkHandler()

    @Published var pendingAction: DeepLinkAction?

    enum DeepLinkAction {
        case showStats
        case showAchievements
        case showSkins
        case showSettings
        case startGame(tutorial: Bool)
        case simulateGameOver(score: Int, combo: Int, absorbed: Int)
    }

    func handle(url: URL) {
        print("[DeepLink] Received: \(url.absoluteString)")
        guard url.scheme == "aether" else { return }
        let host = url.host ?? ""
        let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []

        switch host {
        case "menu":
            pendingAction = nil
        case "stats":
            pendingAction = .showStats
        case "achievements":
            pendingAction = .showAchievements
        case "skins":
            pendingAction = .showSkins
        case "settings":
            pendingAction = .showSettings
        case "play":
            pendingAction = .startGame(tutorial: false)
        case "tutorial":
            pendingAction = .startGame(tutorial: true)
        case "gameover":
            let score = Int(queryItems.first(where: { $0.name == "score" })?.value ?? "0") ?? 0
            let combo = Int(queryItems.first(where: { $0.name == "combo" })?.value ?? "0") ?? 0
            let absorbed = Int(queryItems.first(where: { $0.name == "absorbed" })?.value ?? "0") ?? 0
            pendingAction = .simulateGameOver(score: score, combo: combo, absorbed: absorbed)
        default:
            break
        }
    }

    func consume() -> DeepLinkAction? {
        let action = pendingAction
        pendingAction = nil
        return action
    }
}
