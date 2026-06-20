import SwiftUI

// MARK: - RewardsView (Medals + Perks combined)

struct RewardsView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    @State private var selectedTab = 0
    @Namespace private var pickerNS

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                VStack(spacing: 0) {
                    statsBar
                    tabPicker
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)

                    if selectedTab == 0 {
                        medalsScroll
                            .transition(.asymmetric(
                                insertion: .move(edge: .leading).combined(with: .opacity),
                                removal: .move(edge: .trailing).combined(with: .opacity)
                            ))
                    } else {
                        perksScroll
                            .transition(.asymmetric(
                                insertion: .move(edge: .trailing).combined(with: .opacity),
                                removal: .move(edge: .leading).combined(with: .opacity)
                            ))
                    }
                }
            }
            .navigationTitle("Rewards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(AppColors.background, for: .navigationBar)
        }
    }

    // MARK: - Stats bar

    private var statsBar: some View {
        let unlocked = persistence.achievements.filter(\.isUnlocked).count
        let total = persistence.achievements.count
        let perksUnlocked = persistence.unlockedPerkIds.count
        return HStack(spacing: 0) {
            miniStat(value: "\(unlocked)/\(total)", label: "Medals",
                     icon: "medal.fill", color: Color(hex: "#F59E0B"))
            statLine
            miniStat(value: "\(persistence.careerPoints) CP", label: "Balance",
                     icon: "crown.fill", color: AppColors.accent)
            statLine
            miniStat(value: "\(perksUnlocked)/\(Perk.all.count)", label: "Perks",
                     icon: "bolt.fill", color: AppColors.primary)
        }
        .padding(.vertical, 10)
        .background(AppColors.surface)
        .overlay(Rectangle().fill(AppColors.cardBorder).frame(height: 1), alignment: .bottom)
    }

    private func miniStat(value: String, label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(AppFonts.mono(13))
                    .foregroundColor(AppColors.textPrimary)
                Text(label)
                    .font(AppFonts.caption(10))
                    .foregroundColor(AppColors.textMuted)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var statLine: some View {
        Rectangle().fill(AppColors.cardBorder).frame(width: 1, height: 30)
    }

    // MARK: - Picker

    private var tabPicker: some View {
        HStack(spacing: 0) {
            pickerTab(label: "Medals", icon: "medal.fill", index: 0, color: Color(hex: "#F59E0B"))
            pickerTab(label: "Perks", icon: "bolt.fill", index: 1, color: AppColors.primary)
        }
        .padding(3)
        .background(AppColors.surfaceRaised)
        .clipShape(RoundedRectangle(cornerRadius: 13))
        .overlay(RoundedRectangle(cornerRadius: 13).stroke(AppColors.cardBorder, lineWidth: 1))
    }

    private func pickerTab(label: String, icon: String, index: Int, color: Color) -> some View {
        let selected = selectedTab == index
        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.72)) {
                selectedTab = index
            }
        } label: {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                Text(label)
                    .font(AppFonts.heading(14))
            }
            .foregroundColor(selected ? .white : AppColors.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(color)
                        .matchedGeometryEffect(id: "pill", in: pickerNS)
                        .shadow(color: color.opacity(0.35), radius: 6, y: 2)
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Medals scroll

    private struct AchievementCategory {
        let title: String
        let icon: String
        let color: Color
        let ids: [String]
    }

    private let categories: [AchievementCategory] = [
        AchievementCategory(title: "Career",    icon: "flag.checkered",     color: Color(hex: "#10B981"),
            ids: ["first_run","reach_local","reach_academy","reach_pro","reach_stardom","reach_stardom_twice"]),
        AchievementCategory(title: "Runs",      icon: "arrow.clockwise",    color: Color(hex: "#3B82F6"),
            ids: ["5_runs","runs_10","runs_25","runs_50","runs_100"]),
        AchievementCategory(title: "Score",     icon: "chart.line.uptrend.xyaxis", color: Color(hex: "#8B5CF6"),
            ids: ["score_50","score_100","score_250","score_500","score_750","score_1000","score_1500","score_2000"]),
        AchievementCategory(title: "Cards",     icon: "square.stack.fill",  color: Color(hex: "#F59E0B"),
            ids: ["cards_10","cards_25","50_cards","cards_75","cards_100"]),
        AchievementCategory(title: "Resources", icon: "slider.horizontal.3",color: Color(hex: "#EF4444"),
            ids: ["end_skill_80","end_fame_80","end_money_80","end_morale_80",
                  "end_skill_100","end_fame_100","end_money_100","end_morale_100"]),
        AchievementCategory(title: "Balance",   icon: "equal.circle.fill",  color: Color(hex: "#06B6D4"),
            ids: ["balanced","end_all_50","end_all_60"]),
        AchievementCategory(title: "Victory",   icon: "trophy.fill",        color: Color(hex: "#F59E0B"),
            ids: ["win_any","win_all_50","win_score_1200","win_cards_50","win_low_resource"]),
        AchievementCategory(title: "Failures",  icon: "exclamationmark.triangle.fill", color: Color(hex: "#94A3B8"),
            ids: ["lost_skill","lost_fame","lost_money","lost_morale","all_losses"]),
        AchievementCategory(title: "Special",   icon: "sparkles",           color: Color(hex: "#EC4899"),
            ids: ["resource_90","high_score_lost","early_loss","long_game","collector_5"]),
    ]

    private var medalsScroll: some View {
        let byId = Dictionary(uniqueKeysWithValues: persistence.achievements.map { ($0.id, $0) })
        return ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.sm) {
                progressCard
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.xs)

                ForEach(categories, id: \.title) { cat in
                    let catAchs = cat.ids.compactMap { byId[$0] }
                    if !catAchs.isEmpty {
                        categorySection(cat: cat, achievements: catAchs)
                    }
                }
                Spacer().frame(height: AppSpacing.xl)
            }
        }
    }

    private func categorySection(cat: AchievementCategory, achievements: [Achievement]) -> some View {
        let unlockedCount = achievements.filter(\.isUnlocked).count
        return VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack(spacing: 8) {
                Image(systemName: cat.icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(cat.color)
                Text(cat.title.uppercased())
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.textMuted)
                    .tracking(1.5)
                Spacer()
                Text("\(unlockedCount)/\(achievements.count)")
                    .font(AppFonts.caption(11))
                    .foregroundColor(unlockedCount == achievements.count ? cat.color : AppColors.textMuted)
                    .fontWeight(unlockedCount == achievements.count ? .semibold : .regular)
            }
            .padding(.horizontal, AppSpacing.md)

            VStack(spacing: 6) {
                ForEach(achievements) { achievement in
                    AchievementRow(achievement: achievement, accentColor: cat.color)
                        .padding(.horizontal, AppSpacing.md)
                }
            }
        }
        .padding(.top, AppSpacing.xs)
    }

    private var progressCard: some View {
        let unlocked = persistence.achievements.filter(\.isUnlocked).count
        let total = persistence.achievements.count
        let fraction: Double = total > 0 ? Double(unlocked) / Double(total) : 0
        return VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your Medal Collection")
                        .font(AppFonts.heading(16))
                        .foregroundColor(AppColors.textPrimary)
                    Text("\(unlocked) of \(total) unlocked")
                        .font(AppFonts.body(13))
                        .foregroundColor(AppColors.textSecondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(AppColors.surfaceRaised, lineWidth: 5)
                        .frame(width: 52, height: 52)
                    Circle()
                        .trim(from: 0, to: CGFloat(fraction))
                        .stroke(
                            LinearGradient(colors: [Color(hex: "#F59E0B"), Color(hex: "#FBBF24")],
                                           startPoint: .topLeading, endPoint: .bottomTrailing),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 52, height: 52)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(fraction * 100))%")
                        .font(AppFonts.caption(11))
                        .foregroundColor(AppColors.textPrimary)
                        .fontWeight(.semibold)
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(AppColors.surfaceRaised).frame(height: 6)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color(hex: "#F59E0B"), Color(hex: "#FBBF24")],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(width: max(0, geo.size.width * CGFloat(fraction)), height: 6)
                }
            }
            .frame(height: 6)
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(18)
        .overlay(RoundedRectangle(cornerRadius: 18)
            .stroke(Color(hex: "#F59E0B").opacity(0.2), lineWidth: 1))
        .shadow(color: Color(hex: "#F59E0B").opacity(0.06), radius: 12, y: 3)
    }

    // MARK: - Perks scroll

    private var perksScroll: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: AppSpacing.sm) {
                cpCard
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.xs)

                sectionLabel("PERMANENT UPGRADES")

                ForEach(Perk.all) { perk in
                    PerkRow(perk: perk)
                        .padding(.horizontal, AppSpacing.md)
                }
                Spacer().frame(height: AppSpacing.xl)
            }
        }
    }

    private var cpCard: some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(AppColors.accent.opacity(0.15))
                    .frame(width: 52, height: 52)
                Image(systemName: "crown.fill")
                    .font(.system(size: 22))
                    .foregroundColor(AppColors.accent)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text("Career Points")
                    .font(AppFonts.heading(16))
                    .foregroundColor(AppColors.textPrimary)
                Text("Earn by finishing runs, spend on perks")
                    .font(AppFonts.body(12))
                    .foregroundColor(AppColors.textSecondary)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 1) {
                Text("\(persistence.careerPoints)")
                    .font(AppFonts.mono(26))
                    .foregroundColor(AppColors.accent)
                    .fontWeight(.bold)
                Text("available")
                    .font(AppFonts.caption(10))
                    .foregroundColor(AppColors.textMuted)
            }
        }
        .padding(AppSpacing.md)
        .background(
            LinearGradient(
                colors: [AppColors.accent.opacity(0.08), AppColors.accent.opacity(0.03)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .background(AppColors.surface)
        .cornerRadius(18)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.accent.opacity(0.25), lineWidth: 1))
        .shadow(color: AppColors.accent.opacity(0.1), radius: 10, y: 3)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(AppFonts.caption(11))
            .foregroundColor(AppColors.textMuted)
            .tracking(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppSpacing.md)
            .padding(.top, AppSpacing.xs)
    }
}

// MARK: - Achievement Row

struct AchievementRow: View {
    let achievement: Achievement
    var accentColor: Color = Color(hex: "#F59E0B")

    private var tier: (String, Color) {
        let hard = ["reach_stardom_twice","runs_100","score_2000","legend_bonus",
                    "end_skill_100","end_fame_100","end_money_100","end_morale_100",
                    "win_all_50","collector_5"]
        let medium = ["reach_stardom","runs_50","score_1000","score_1500",
                      "end_all_60","win_score_1200","cards_100","runs_25"]
        if hard.contains(achievement.id) {
            return ("🏅", Color(hex: "#A78BFA"))
        } else if medium.contains(achievement.id) {
            return ("🥇", Color(hex: "#F59E0B"))
        } else if achievement.id.hasPrefix("score_5") || achievement.id.hasPrefix("reach_pro") {
            return ("🥈", Color(hex: "#94A3B8"))
        } else {
            return ("🥉", Color(hex: "#B45309"))
        }
    }

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked
                          ? accentColor.opacity(0.15)
                          : AppColors.surfaceRaised)
                    .frame(width: 46, height: 46)
                if achievement.isUnlocked {
                    Text(tier.0)
                        .font(.system(size: 22))
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColors.textMuted.opacity(0.5))
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(achievement.title)
                    .font(AppFonts.heading(14))
                    .foregroundColor(achievement.isUnlocked ? AppColors.textPrimary : AppColors.textMuted)
                Text(achievement.description)
                    .font(AppFonts.body(12))
                    .foregroundColor(achievement.isUnlocked ? AppColors.textSecondary : AppColors.textMuted.opacity(0.7))
                if let date = achievement.unlockedDate {
                    Text(formattedDate(date))
                        .font(AppFonts.caption(10))
                        .foregroundColor(accentColor)
                }
            }

            Spacer(minLength: 4)

            if achievement.isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(accentColor)
                    .font(.system(size: 18, weight: .semibold))
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, 10)
        .background(achievement.isUnlocked
                    ? accentColor.opacity(0.04)
                    : AppColors.surface)
        .background(AppColors.surface)
        .cornerRadius(13)
        .overlay(
            RoundedRectangle(cornerRadius: 13)
                .stroke(
                    achievement.isUnlocked ? accentColor.opacity(0.25) : AppColors.cardBorder,
                    lineWidth: 1
                )
        )
        .shadow(color: achievement.isUnlocked
                ? accentColor.opacity(0.08)
                : Color(hex: "#0F172A").opacity(0.03),
                radius: achievement.isUnlocked ? 6 : 4, y: 2)
    }

    private func formattedDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateStyle = .short
        return "Unlocked \(f.string(from: date))"
    }
}

// MARK: - Perk Row

struct PerkRow: View {
    let perk: Perk
    @ObservedObject private var persistence = PersistenceService.shared

    private var isUnlocked: Bool { persistence.unlockedPerkIds.contains(perk.id) }
    private var canAfford: Bool { persistence.careerPoints >= perk.cost }

    private var isPremium: Bool { perk.scoreMultiplier > 1.0 }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(iconBg)
                        .frame(width: 48, height: 48)
                    Image(systemName: perk.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(iconColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(perk.title)
                            .font(AppFonts.heading(15))
                            .foregroundColor(AppColors.textPrimary)
                        if isPremium {
                            Text("×\(String(format: "%.1f", perk.scoreMultiplier))")
                                .font(AppFonts.caption(10))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "#8B5CF6"))
                                .cornerRadius(6)
                        }
                    }
                    Text(perk.description)
                        .font(AppFonts.body(13))
                        .foregroundColor(AppColors.textSecondary)
                }

                Spacer(minLength: 4)

                if isUnlocked {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.system(size: 22))
                } else {
                    Button {
                        persistence.unlockPerk(id: perk.id)
                    } label: {
                        VStack(spacing: 1) {
                            Text("\(perk.cost)")
                                .font(AppFonts.mono(16))
                                .fontWeight(.bold)
                            Text("CP")
                                .font(AppFonts.caption(9))
                        }
                        .foregroundColor(canAfford ? .white : AppColors.textMuted)
                        .frame(width: 52, height: 44)
                        .background(canAfford ? AppColors.accent : AppColors.surfaceSunken)
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                    .disabled(!canAfford)
                }
            }

            if hasBonuses {
                bonusPills
            }
        }
        .padding(AppSpacing.md)
        .background(isUnlocked
                    ? AppColors.primary.opacity(0.04)
                    : AppColors.surface)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(isUnlocked
                        ? AppColors.primary.opacity(0.25)
                        : (isPremium ? Color(hex: "#8B5CF6").opacity(0.2) : AppColors.cardBorder),
                        lineWidth: 1)
        )
        .shadow(color: Color(hex: "#0F172A").opacity(0.04), radius: 6, y: 2)
    }

    private var iconBg: Color {
        if isUnlocked { return AppColors.primary.opacity(0.12) }
        if isPremium  { return Color(hex: "#8B5CF6").opacity(0.12) }
        return AppColors.surfaceRaised
    }

    private var iconColor: Color {
        if isUnlocked { return AppColors.primary }
        if isPremium  { return Color(hex: "#8B5CF6") }
        return AppColors.textMuted
    }

    private var hasBonuses: Bool {
        perk.bonusSkill != 0 || perk.bonusFame != 0 ||
        perk.bonusMoney != 0 || perk.bonusMorale != 0
    }

    private var bonusPills: some View {
        HStack(spacing: 6) {
            if perk.bonusSkill != 0 { bonusPill("Skill", value: perk.bonusSkill, color: AppColors.skillColor) }
            if perk.bonusFame   != 0 { bonusPill("Fame",  value: perk.bonusFame,  color: AppColors.fameColor)  }
            if perk.bonusMoney  != 0 { bonusPill("Money", value: perk.bonusMoney, color: AppColors.moneyColor) }
            if perk.bonusMorale != 0 { bonusPill("Morale",value: perk.bonusMorale,color: AppColors.moraleColor)}
            Spacer()
        }
    }

    private func bonusPill(_ label: String, value: Int, color: Color) -> some View {
        HStack(spacing: 3) {
            Text(value > 0 ? "+\(value)" : "\(value)")
                .font(AppFonts.caption(11))
                .fontWeight(.semibold)
                .foregroundColor(value > 0 ? color : AppColors.danger)
            Text(label)
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background((value > 0 ? color : AppColors.danger).opacity(0.1))
        .cornerRadius(7)
    }
}
