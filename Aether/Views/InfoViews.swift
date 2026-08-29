import SwiftUI

/// 统计
struct StatsView: View {
    @EnvironmentObject var dataStore: GameDataStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerCard
                    statsGrid
                }
                .padding()
            }
            .background(Color(red: 0.03, green: 0.03, blue: 0.08).ignoresSafeArea())
            .navigationTitle("统计数据")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(SpiritColor.cyan.color)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var headerCard: some View {
        VStack(spacing: 8) {
            Image(systemName: "crown.fill")
                .font(.system(size: 40))
                .foregroundColor(.yellow)
                .shadow(color: .yellow.opacity(0.5), radius: 15)
            Text("最高分")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
                .tracking(4)
            Text("\(dataStore.stats.highScore)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundColor(.yellow)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(
            LinearGradient(colors: [Color.yellow.opacity(0.1), Color.orange.opacity(0.05)],
                           startPoint: .top, endPoint: .bottom)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                  spacing: 12) {
            StatCard(icon: "gamecontroller.fill", title: "总游戏数", value: "\(dataStore.stats.totalGames)", color: SpiritColor.cyan.color)
            StatCard(icon: "sum", title: "累计分数", value: "\(dataStore.stats.totalScore)", color: SpiritColor.magenta.color)
            StatCard(icon: "flame.fill", title: "最高连击", value: "\(dataStore.stats.bestCombo)", color: .orange)
            StatCard(icon: "circle.hexagongrid.fill", title: "总吸收", value: "\(dataStore.stats.totalAbsorbed)", color: SpiritColor.yellow.color)
            StatCard(icon: "chart.line.uptrend.xyaxis", title: "平均分",
                     value: String(format: "%.0f", dataStore.stats.averageScore), color: .green)
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 20)).foregroundColor(color)
            Text(value).font(.system(size: 22, weight: .bold, design: .rounded)).foregroundColor(.white)
            Text(title).font(.system(size: 10)).foregroundColor(.white.opacity(0.5))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color.opacity(0.2), lineWidth: 1))
    }
}

/// 成就
struct AchievementsView: View {
    @EnvironmentObject var dataStore: GameDataStore
    @Environment(\.dismiss) var dismiss

    private var unlockedCount: Int { dataStore.achievements.filter { $0.isUnlocked }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    VStack(spacing: 4) {
                        Text("\(unlockedCount) / \(dataStore.achievements.count)")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                        Text("已解锁成就")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.5))
                        ProgressView(value: Double(unlockedCount), total: Double(dataStore.achievements.count))
                            .tint(.yellow)
                            .padding(.horizontal, 40)
                            .padding(.top, 8)
                    }
                    .padding(.vertical, 20)
                    ForEach(dataStore.achievements) { achievement in
                        AchievementRow(achievement: achievement)
                    }
                }
                .padding()
            }
            .background(Color(red: 0.03, green: 0.03, blue: 0.08).ignoresSafeArea())
            .navigationTitle("成就")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(SpiritColor.cyan.color)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct AchievementRow: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.yellow.opacity(0.2) : Color.white.opacity(0.05))
                    .frame(width: 50, height: 50)
                Image(systemName: achievement.icon)
                    .font(.system(size: 22))
                    .foregroundColor(achievement.isUnlocked ? .yellow : .white.opacity(0.3))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(achievement.isUnlocked ? .white : .white.opacity(0.5))
                Text(achievement.description)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                if !achievement.isUnlocked {
                    ProgressView(value: achievement.progress, total: achievement.target)
                        .tint(SpiritColor.cyan.color)
                }
            }
            Spacer()
            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.yellow)
            }
        }
        .padding()
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(achievement.isUnlocked ? Color.yellow.opacity(0.3) : Color.clear, lineWidth: 1)
        )
    }
}

/// 皮肤
struct SkinsView: View {
    @EnvironmentObject var dataStore: GameDataStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                          spacing: 12) {
                    ForEach(dataStore.skins) { skin in
                        SkinCard(
                            skin: skin,
                            isSelected: dataStore.selectedSkinId == skin.id,
                            onSelect: {
                                AudioManager.shared.playButtonTap()
                                HapticManager.impact(.medium)
                                dataStore.selectSkin(skin.id)
                            }
                        )
                    }
                }
                .padding()
            }
            .background(Color(red: 0.03, green: 0.03, blue: 0.08).ignoresSafeArea())
            .navigationTitle("灵体皮肤")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(SpiritColor.cyan.color)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct SkinCard: View {
    let skin: SpiritSkin
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(uiColor: skin.primaryColor),
                                    Color(uiColor: skin.primaryColor).opacity(0.3),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 40
                            )
                        )
                        .frame(width: 80, height: 80)
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(uiColor: skin.primaryColor),
                                    Color(uiColor: UIColor(hex: skin.secondaryColorHex) ?? .magenta)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 36, height: 36)
                        .shadow(color: Color(uiColor: skin.primaryColor).opacity(0.8), radius: 12)
                }
                .frame(height: 80)
                .opacity(skin.isUnlocked ? 1 : 0.3)

                Text(skin.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(skin.isUnlocked ? .white : .white.opacity(0.4))

                if !skin.isUnlocked {
                    Label(skin.unlockRequirement, systemImage: "lock.fill")
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.4))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                } else if isSelected {
                    Text("已选择")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(SpiritColor.cyan.color)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(isSelected ? Color.cyan.opacity(0.1) : Color.white.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? SpiritColor.cyan.color.opacity(0.5) : Color.white.opacity(0.1),
                            lineWidth: isSelected ? 2 : 1)
            )
        }
        .disabled(!skin.isUnlocked)
    }
}

/// 设置
struct SettingsView: View {
    @EnvironmentObject var dataStore: GameDataStore
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ToggleSetting(
                    icon: "speaker.wave.2.fill",
                    title: "音效",
                    subtitle: "游戏音效和背景音",
                    isOn: Binding(
                        get: { dataStore.soundEnabled },
                        set: { newVal in
                            dataStore.soundEnabled = newVal
                            dataStore.saveSettings()
                            AudioManager.shared.isEnabled = newVal
                        }
                    ),
                    color: SpiritColor.cyan.color
                )
                Divider().background(Color.white.opacity(0.1))
                ToggleSetting(
                    icon: "hand.tap.fill",
                    title: "触觉反馈",
                    subtitle: "震动反馈",
                    isOn: Binding(
                        get: { dataStore.hapticsEnabled },
                        set: { newVal in
                            dataStore.hapticsEnabled = newVal
                            dataStore.saveSettings()
                            HapticManager.enabled = newVal
                        }
                    ),
                    color: SpiritColor.magenta.color
                )
                Spacer()
                VStack(spacing: 4) {
                    Text("AETHER")
                        .font(.system(size: 14, weight: .light))
                        .foregroundColor(.white.opacity(0.4))
                        .tracking(4)
                    Text("v1.0")
                        .font(.system(size: 10))
                        .foregroundColor(.white.opacity(0.3))
                }
                .padding(.bottom, 30)
            }
            .background(Color(red: 0.03, green: 0.03, blue: 0.08).ignoresSafeArea())
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { dismiss() }
                        .foregroundColor(SpiritColor.cyan.color)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ToggleSetting: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 15, weight: .medium)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 11)).foregroundColor(.white.opacity(0.4))
            }
            Spacer()
            Toggle("", isOn: $isOn).labelsHidden().tint(color)
        }
        .padding()
    }
}
