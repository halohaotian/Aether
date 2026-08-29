import SwiftUI

/// 暂停面板
struct PauseView: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onQuit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.95).ignoresSafeArea()
            VStack(spacing: 30) {
                Text("暂停")
                    .font(.system(size: 32, weight: .light))
                    .foregroundColor(.white)
                    .tracking(8)
                VStack(spacing: 14) {
                    Button(action: onResume) {
                        PauseButtonLabel(text: "继续", icon: "play.fill", color: SpiritColor.cyan.color)
                    }
                    Button(action: onRestart) {
                        PauseButtonLabel(text: "重新开始", icon: "arrow.clockwise", color: SpiritColor.yellow.color)
                    }
                    Button(action: onQuit) {
                        PauseButtonLabel(text: "回到主菜单", icon: "house.fill", color: SpiritColor.magenta.color)
                    }
                }
            }
        }
    }
}

struct PauseButtonLabel: View {
    let text: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 14))
            Text(text).font(.system(size: 16, weight: .medium))
        }
        .foregroundColor(.white)
        .frame(width: 220, height: 50)
        .background(color.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: 25))
        .overlay(RoundedRectangle(cornerRadius: 25).stroke(color.opacity(0.5), lineWidth: 1))
    }
}

/// 游戏结束
struct GameOverView: View {
    @Binding var gameState: GameState
    @EnvironmentObject var dataStore: GameDataStore

    @State private var animateScore = false
    @State private var showButtons = false

    var body: some View {
        ZStack {
            // 背景彩色光斑
            ZStack {
                ForEach(0..<5) { i in
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [colorForIndex(i).opacity(0.15), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 400, height: 400)
                        .position(
                            x: CGFloat.random(in: 50...350),
                            y: CGFloat.random(in: 100...700)
                        )
                        .blur(radius: 30)
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                Text("游戏结束")
                    .font(.system(size: 28, weight: .light))
                    .foregroundColor(.white.opacity(0.5))
                    .tracking(8)
                    .padding(.bottom, 30)
                scoreDisplay
                statsRow
                    .padding(.top, 30)
                    .opacity(showButtons ? 1 : 0)
                Spacer()
                actionButtons
                    .opacity(showButtons ? 1 : 0)
                Spacer()
            }
            .padding(.horizontal, 40)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animateScore = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showButtons = true
            }
        }
    }

    private func colorForIndex(_ i: Int) -> Color {
        [SpiritColor.cyan.color, SpiritColor.magenta.color, SpiritColor.yellow.color, .orange, .purple][i % 5]
    }

    private var scoreDisplay: some View {
        VStack(spacing: 8) {
            Text("\(dataStore.stats.highScore)")
                .font(.system(size: 80, weight: .ultraLight, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [SpiritColor.cyan.color, SpiritColor.magenta.color],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .scaleEffect(animateScore ? 1.0 : 0.3)
                .shadow(color: SpiritColor.cyan.color.opacity(0.5), radius: 30)
            Text("分数")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.4))
                .tracking(4)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 40) {
            StatItem(value: "\(dataStore.stats.bestCombo)", label: "最高连击", color: .orange)
            Divider().frame(height: 40).background(Color.white.opacity(0.2))
            StatItem(value: "\(dataStore.stats.totalGames)", label: "总游戏数", color: SpiritColor.cyan.color)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 14) {
            Button {
                AudioManager.shared.playButtonTap()
                HapticManager.impact(.medium)
                gameState = .playing
            } label: {
                PrimaryButtonLabel(text: "再来一局", icon: "arrow.clockwise")
            }
            Button {
                AudioManager.shared.playButtonTap()
                gameState = .menu
            } label: {
                SecondaryButtonLabel(text: "回到主菜单", icon: "house.fill")
            }
        }
    }
}

struct StatItem: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.white.opacity(0.4))
                .tracking(2)
        }
    }
}
