import SwiftUI

/// 游戏状态机
enum GameState: Equatable {
    case menu
    case tutorial
    case playing
    case gameOver
}

/// 根视图
struct RootView: View {
    @StateObject private var dataStore = GameDataStore.shared
    @EnvironmentObject var deepLink: DeepLinkHandler
    @State private var gameState: GameState
    @State private var presentedSheet: RootSheet?
    @State private var initialSheet: RootSheet?

    enum RootSheet: String, Identifiable {
        case stats, achievements, skins, settings
        var id: String { rawValue }
    }

    init() {
        // 启动参数支持(用于自动化测试):
        //   -uitest-screen <name>   直接打开某个二级页面
        //   -uitest-game            直接进入游戏
        //   -uitest-tutorial        直接进入教程
        //   -uitest-gameover <score> <combo>  模拟游戏结束
        let args = ProcessInfo.processInfo.arguments
        var initial: GameState = .menu
        var sheet: RootSheet?

        if let idx = args.firstIndex(of: "-uitest-screen"), idx + 1 < args.count {
            sheet = RootSheet(rawValue: args[idx + 1])
        } else if args.contains("-uitest-game") {
            initial = .playing
        } else if args.contains("-uitest-tutorial") {
            initial = .tutorial
        } else if let idx = args.firstIndex(of: "-uitest-gameover"), idx + 3 < args.count {
            // 通过延迟任务在 mainmenu 之后处理
            UitestBridge.pendingGameOver = (
                score: Int(args[idx + 1]) ?? 0,
                combo: Int(args[idx + 2]) ?? 0,
                absorbed: Int(args[idx + 3]) ?? 0
            )
        }
        _gameState = State(initialValue: initial)
        _initialSheet = State(initialValue: sheet)
    }

    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()

            switch gameState {
            case .menu:
                MainMenuView(gameState: $gameState)
                    .transition(.opacity)
            case .tutorial:
                GameContainerView(gameState: $gameState, isTutorial: true)
                    .transition(.opacity)
            case .playing:
                GameContainerView(gameState: $gameState, isTutorial: false)
                    .transition(.opacity)
            case .gameOver:
                GameOverView(gameState: $gameState)
                    .transition(.opacity)
            }
        }
        .environmentObject(dataStore)
        .preferredColorScheme(.dark)
        .statusBarHidden(true)
        .sheet(item: $presentedSheet) { sheet in
            switch sheet {
            case .stats: StatsView()
            case .achievements: AchievementsView()
            case .skins: SkinsView()
            case .settings: SettingsView()
            }
        }
        .onReceive(deepLink.$pendingAction) { action in
            guard let action = action else { return }
            handleDeepLink(action)
        }
        .onAppear {
            // 处理启动时的 sheet 和 gameover
            if let sheet = initialSheet {
                presentedSheet = sheet
                initialSheet = nil
            }
            if let pending = UitestBridge.pendingGameOver {
                UitestBridge.pendingGameOver = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    dataStore.recordGameEnd(
                        score: pending.score,
                        maxCombo: pending.combo,
                        absorbed: pending.absorbed
                    )
                    gameState = .gameOver
                }
            }
        }
    }

    private func handleDeepLink(_ action: DeepLinkHandler.DeepLinkAction) {
        switch action {
        case .showStats:
            presentedSheet = .stats
        case .showAchievements:
            presentedSheet = .achievements
        case .showSkins:
            presentedSheet = .skins
        case .showSettings:
            presentedSheet = .settings
        case .startGame(let isTutorial):
            gameState = isTutorial ? .tutorial : .playing
        case .simulateGameOver(let score, let combo, let absorbed):
            dataStore.recordGameEnd(score: score, maxCombo: combo, absorbed: absorbed)
            gameState = .gameOver
        }
        _ = deepLink.consume()
    }
}

/// 背景渐变
struct BackgroundView: View {
    @State private var phase = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.02, green: 0.02, blue: 0.08),
                    Color(red: 0.05, green: 0.02, blue: 0.12),
                    Color(red: 0.02, green: 0.02, blue: 0.06),
                ],
                startPoint: phase ? .topLeading : .bottomTrailing,
                endPoint: phase ? .bottomTrailing : .topLeading
            )
            .animation(.easeInOut(duration: 6).repeatForever(autoreverses: true), value: phase)

            StarryBackground()
        }
        .onAppear { phase = true }
    }
}

private struct StarInfo: Identifiable {
    let id: Int
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
    let speed: Double
}

struct StarryBackground: View {
    private let stars: [StarInfo] = (0..<80).map { i in
        StarInfo(
            id: i,
            x: CGFloat.random(in: 0...1),
            y: CGFloat.random(in: 0...1),
            size: CGFloat.random(in: 0.5...2.5),
            opacity: Double.random(in: 0.2...0.8),
            speed: Double.random(in: 1.5...4.0)
        )
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(stars) { star in
                    TwinkleStar(size: star.size, opacity: star.opacity, speed: star.speed)
                        .position(x: star.x * geo.size.width, y: star.y * geo.size.height)
                }
            }
        }
    }
}

struct TwinkleStar: View {
    let size: CGFloat
    let opacity: Double
    let speed: Double

    @State private var on = false

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: size, height: size)
            .opacity(on ? opacity * 0.3 : opacity)
            .animation(.easeInOut(duration: speed).repeatForever(autoreverses: true), value: on)
            .onAppear { on = true }
    }
}
