import SwiftUI

/// 主菜单
struct MainMenuView: View {
    @Binding var gameState: GameState
    @EnvironmentObject var dataStore: GameDataStore

    @State private var orbs = false
    @State private var showStats = false
    @State private var showAchievements = false
    @State private var showSkins = false
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            titleSection
            Spacer()
            mainButtons
            Spacer()
            bottomToolbar
        }
        .padding(.horizontal, 40)
        .padding(.bottom, 50)
        .sheet(isPresented: $showStats) { StatsView().presentationDetents([.medium]) }
        .sheet(isPresented: $showAchievements) { AchievementsView() }
        .sheet(isPresented: $showSkins) { SkinsView() }
        .sheet(isPresented: $showSettings) { SettingsView().presentationDetents([.medium]) }
    }

    private var titleSection: some View {
        ZStack {
            ForEach(0..<3) { i in
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [
                                SpiritColor.cyan.color.opacity(0.4), .clear,
                                SpiritColor.magenta.color.opacity(0.4), .clear,
                                SpiritColor.yellow.color.opacity(0.4), .clear
                            ],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round)
                    )
                    .frame(width: 180 + CGFloat(i * 30), height: 180 + CGFloat(i * 30))
                    .rotationEffect(.degrees(orbs ? 360 : 0))
                    .animation(
                        .linear(duration: Double(15 + i * 8)).repeatForever(autoreverses: false),
                        value: orbs
                    )
            }

            VStack(spacing: 8) {
                Text("AETHER")
                    .font(.system(size: 52, weight: .ultraLight))
                    .tracking(12)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [SpiritColor.cyan.color, SpiritColor.magenta.color, SpiritColor.yellow.color],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: SpiritColor.cyan.color.opacity(0.5), radius: 20)
                Text("色彩共鸣")
                    .font(.system(size: 14, weight: .light))
                    .tracking(6)
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .onAppear { orbs = true }
    }

    private var mainButtons: some View {
        VStack(spacing: 16) {
            if dataStore.stats.totalGames == 0 {
                Button {
                    AudioManager.shared.playButtonTap()
                    HapticManager.impact(.medium)
                    gameState = .tutorial
                } label: {
                    PrimaryButtonLabel(text: "开始游戏", icon: "play.fill")
                }
            } else {
                Button {
                    AudioManager.shared.playButtonTap()
                    HapticManager.impact(.medium)
                    gameState = .playing
                } label: {
                    PrimaryButtonLabel(text: "继续游戏", icon: "play.fill")
                }
                Button {
                    AudioManager.shared.playButtonTap()
                    HapticManager.impact(.light)
                    gameState = .tutorial
                } label: {
                    SecondaryButtonLabel(text: "重新教程", icon: "graduationcap.fill")
                }
            }

            if dataStore.stats.highScore > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.yellow)
                    Text("最高分")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.5))
                    Text("\(dataStore.stats.highScore)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.yellow)
                }
                .padding(.top, 8)
            }
        }
    }

    private var bottomToolbar: some View {
        HStack(spacing: 30) {
            ToolbarButton(icon: "chart.bar.fill", label: "统计") {
                AudioManager.shared.playButtonTap(); showStats = true
            }
            ToolbarButton(icon: "trophy.fill", label: "成就") {
                AudioManager.shared.playButtonTap(); showAchievements = true
            }
            ToolbarButton(icon: "sparkles", label: "皮肤") {
                AudioManager.shared.playButtonTap(); showSkins = true
            }
            ToolbarButton(icon: "gearshape.fill", label: "设置") {
                AudioManager.shared.playButtonTap(); showSettings = true
            }
        }
    }
}

/// 主按钮
struct PrimaryButtonLabel: View {
    let text: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
            Text(text)
                .font(.system(size: 20, weight: .semibold))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            LinearGradient(
                colors: [
                    Color(red: 0.0, green: 0.85, blue: 1.0).opacity(0.9),
                    Color(red: 1.0, green: 0.18, blue: 1.0).opacity(0.9)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .shadow(color: Color(red: 0.0, green: 0.85, blue: 1.0).opacity(0.4), radius: 20)
    }
}

/// 次按钮
struct SecondaryButtonLabel: View {
    let text: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
            Text(text)
                .font(.system(size: 16, weight: .medium))
        }
        .foregroundColor(.white.opacity(0.7))
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.15), lineWidth: 1))
    }
}

/// 工具栏按钮
struct ToolbarButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.white.opacity(0.8))
                Text(label)
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(width: 60, height: 60)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}
