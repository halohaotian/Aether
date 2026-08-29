import SwiftUI
import SpriteKit

/// 游戏容器 — 包装 SpriteKit 场景 + SwiftUI HUD
struct GameContainerView: View {
    @Binding var gameState: GameState
    @EnvironmentObject var dataStore: GameDataStore
    let isTutorial: Bool

    @State private var scene: AetherGameScene?
    @State private var score = 0
    @State private var combo = 0
    @State private var lives = 3
    @State private var showPause = false

    var body: some View {
        ZStack {
            // 黑色背景 — 防止 SpriteKit 未初始化时透传
            Color.black.ignoresSafeArea()

            if let scene = scene {
                SpriteView(scene: scene, options: [.ignoresSiblingOrder])
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            // HUD 顶层 — SwiftUI
            VStack {
                topBar
                Spacer()
                bottomHint
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 30)
        }
        .onAppear {
            if scene == nil {
                setupScene()
            }
        }
        .sheet(isPresented: $showPause) {
            PauseView(
                onResume: {
                    showPause = false
                },
                onRestart: {
                    scene?.restartGame()
                    showPause = false
                },
                onQuit: {
                    showPause = false
                    gameState = .menu
                }
            )
            .presentationDetents([.medium])
        }
    }

    private func setupScene() {
        let screenSize = UIScreen.main.bounds.size
        let newScene = AetherGameScene(size: screenSize)
        newScene.scaleMode = .aspectFill
        newScene.gameDelegate = GameDelegateBridge(
            onScoreUpdate: { s, c, l in
                score = s; combo = c; lives = l
            },
            onGameEnd: { finalScore, maxCombo, absorbed in
                dataStore.recordGameEnd(score: finalScore, maxCombo: maxCombo, absorbed: absorbed)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    gameState = .gameOver
                }
            }
        )
        newScene.setTutorialMode(isTutorial)
        scene = newScene
    }

    private var topBar: some View {
        HStack {
            Button {
                AudioManager.shared.playButtonTap()
                showPause = true
            } label: {
                Image(systemName: "pause.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
                    .frame(width: 40, height: 40)
                    .background(Color.black.opacity(0.3))
                    .clipShape(Circle())
            }

            Spacer()

            VStack(spacing: 2) {
                Text("\(score)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .monospacedDigit()
                if combo >= 3 {
                    let tier = GameRules.comboTier(for: combo)
                    Text("×\(tier.multiplier, specifier: "%.1f") · \(combo) COMBO")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(tierColor(tier))
                }
            }

            Spacer()

            HStack(spacing: 6) {
                ForEach(0..<3) { i in
                    Circle()
                        .fill(i < lives ? Color.red.opacity(0.9) : Color.clear)
                        .frame(width: 12, height: 12)
                        .overlay(
                            Circle().stroke(
                                i < lives ? Color.red.opacity(0.5) : Color.white.opacity(0.2),
                                lineWidth: 1.5
                            )
                        )
                }
            }
            .frame(width: 40, height: 40)
        }
    }

    private var bottomHint: some View {
        HStack(spacing: 0) {
            ForEach(SpiritColor.allCases, id: \.self) { color in
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.color.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(color.color.opacity(0.2), lineWidth: 1)
                    )
                    .overlay(
                        VStack(spacing: 4) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 14))
                                .foregroundColor(color.color.opacity(0.5))
                            Text(color.name)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(color.color.opacity(0.7))
                        }
                    )
                    .frame(height: 50)
            }
        }
        .opacity(isTutorial ? 1.0 : 0.3)
    }

    private func tierColor(_ tier: ComboTier) -> Color {
        switch tier {
        case .base: return .white
        case .tier1: return .cyan
        case .tier2: return SpiritColor.magenta.color
        case .tier3: return .yellow
        case .tier4: return .orange
        }
    }
}

/// 代理桥接
final class GameDelegateBridge: NSObject, GameSceneDelegate {
    let onScoreUpdate: (Int, Int, Int) -> Void
    let onGameEnd: (Int, Int, Int) -> Void

    init(onScoreUpdate: @escaping (Int, Int, Int) -> Void,
         onGameEnd: @escaping (Int, Int, Int) -> Void) {
        self.onScoreUpdate = onScoreUpdate
        self.onGameEnd = onGameEnd
    }

    func gameDidUpdate(score: Int, combo: Int, lives: Int) {
        DispatchQueue.main.async { self.onScoreUpdate(score, combo, lives) }
    }

    func gameDidEnd(score: Int, maxCombo: Int, absorbed: Int) {
        DispatchQueue.main.async { self.onGameEnd(score, maxCombo, absorbed) }
    }
}
