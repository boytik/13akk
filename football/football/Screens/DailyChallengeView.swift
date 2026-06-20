import SwiftUI

struct DailyChallengeView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    @Environment(\.dismiss) private var dismiss
    var onStart: () -> Void

    private let challenge = DailyChallenge.forDate()

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: AppSpacing.lg) {
                            heroSection
                                .padding(.horizontal, AppSpacing.md)
                                .padding(.top, AppSpacing.lg)

                            rulesCard
                                .padding(.horizontal, AppSpacing.md)

                            startingStatsCard
                                .padding(.horizontal, AppSpacing.md)

                            if let record = todayRecord {
                                bestRunCard(record)
                                    .padding(.horizontal, AppSpacing.md)
                            }

                            Spacer().frame(height: AppSpacing.xl)
                        }
                    }

                    actionBar
                }
            }
            .navigationTitle("Daily Challenge")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .toolbarBackground(AppColors.background, for: .navigationBar)
        }
    }

    private var todayRecord: DailyChallengeRecord? {
        guard let r = persistence.dailyChallengeRecord,
              r.dateString == challenge.dateString else { return nil }
        return r
    }

    private var heroSection: some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(AppColors.primary.opacity(0.10))
                    .frame(width: 80, height: 80)
                Image(systemName: "flame.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(AppColors.primary)
            }
            Text(challenge.title)
                .font(AppFonts.display(28))
                .foregroundColor(AppColors.textPrimary)
            Text(challenge.subtitle)
                .font(AppFonts.body(15))
                .foregroundColor(AppColors.textSecondary)

            Text(challenge.dateString)
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text("RULES")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(AppColors.accent)
                    .font(.system(size: 18))
                Text(challenge.rulesText)
                    .font(AppFonts.body(15))
                    .foregroundColor(AppColors.textPrimary)
            }
            if challenge.scoreMultiplier > 1.0 {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "multiply.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.system(size: 18))
                    Text("Score multiplier: \(String(format: "%.1f", challenge.scoreMultiplier))×")
                        .font(AppFonts.heading(14))
                        .foregroundColor(AppColors.primary)
                }
            }
        }
        .padding(AppSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
    }

    private var startingStatsCard: some View {
        let r = challenge.startingResources
        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("STARTING RESOURCES")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
            HStack(spacing: AppSpacing.sm) {
                startStat("SKILL",  r.skill,  AppColors.skillColor)
                startStat("FAME",   r.fame,   AppColors.fameColor)
                startStat("MONEY",  r.money,  AppColors.moneyColor)
                startStat("MORALE", r.morale, AppColors.moraleColor)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
    }

    private func startStat(_ label: String, _ value: Int, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(AppFonts.mono(20))
                .foregroundColor(value < 30 ? AppColors.danger : color)
            Text(label)
                .font(AppFonts.caption(9))
                .foregroundColor(AppColors.textMuted)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }

    private func bestRunCard(_ record: DailyChallengeRecord) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: record.won ? "checkmark.seal.fill" : "xmark.seal.fill")
                .font(.system(size: 28))
                .foregroundColor(record.won ? AppColors.primary : AppColors.danger)
            VStack(alignment: .leading, spacing: 2) {
                Text("Today's Best")
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.textMuted)
                    .tracking(1)
                Text("\(record.score) pts · \(record.stage.displayName)")
                    .font(AppFonts.heading(16))
                    .foregroundColor(AppColors.textPrimary)
            }
            Spacer()
            if record.won {
                Text("COMPLETE")
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.primary)
                    .tracking(1)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, 4)
                    .background(AppColors.primary.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(record.won ? AppColors.primary.opacity(0.3) : AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
    }

    private var actionBar: some View {
        VStack(spacing: AppSpacing.sm) {
            PrimaryButton(title: todayRecord != nil ? "Play Again" : "Start Challenge", icon: "flame.fill") {
                dismiss()
                onStart()
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.background)
    }
}
