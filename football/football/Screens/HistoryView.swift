import SwiftUI

struct HistoryView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var selectedRun: RunRecord? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                if persistence.runHistory.isEmpty {
                    emptyState
                } else {
                    runList
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppColors.background, for: .navigationBar)
        }
        .sheet(item: $selectedRun) { run in
            RunDetailView(run: run)
        }
    }

    private var emptyState: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: "clock.badge.questionmark")
                .font(.system(size: 56))
                .foregroundColor(AppColors.textMuted)
            Text("No runs yet")
                .font(AppFonts.heading(22))
                .foregroundColor(AppColors.textPrimary)
            Text("Play your first run to see your history here")
                .font(AppFonts.body(15))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private var runList: some View {
        ScrollView {
            LazyVStack(spacing: AppSpacing.sm) {
                overallStats
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.md)

                Text("ALL RUNS")
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.textMuted)
                    .tracking(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.sm)

                ForEach(persistence.runHistory) { run in
                    RunRowView(run: run, isPersonalBest: run.finalScore == persistence.bestScore)
                        .padding(.horizontal, AppSpacing.md)
                        .onTapGesture { selectedRun = run }
                }
                .padding(.bottom, AppSpacing.xl)
            }
        }
    }

    private var overallStats: some View {
        HStack(spacing: AppSpacing.sm) {
            overallStat(value: "\(persistence.bestScore)", label: "Best Score", icon: "trophy.fill", color: AppColors.accent)
            overallStat(value: "\(persistence.totalRuns)", label: "Runs", icon: "arrow.clockwise", color: AppColors.primary)
            overallStat(value: topStage, label: "Top Stage", icon: "flag.fill", color: AppColors.skillColor)
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 10, y: 3)
    }

    private var topStage: String {
        persistence.runHistory
            .map(\.finalStage)
            .max()
            .map { $0.displayName }
            ?? "—"
    }

    private func overallStat(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
            Text(value)
                .font(AppFonts.heading(18))
                .foregroundColor(AppColors.textPrimary)
            Text(label)
                .font(AppFonts.caption(10))
                .foregroundColor(AppColors.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

struct RunRowView: View {
    let run: RunRecord
    let isPersonalBest: Bool

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            stageIcon
            runInfo
            Spacer()
            scoreBlock
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isPersonalBest ? AppColors.accent.opacity(0.5) : AppColors.cardBorder, lineWidth: 1)
        )
        .shadow(color: Color(hex: "#0F172A").opacity(0.04), radius: 6, y: 2)
    }

    private var stageIcon: some View {
        ZStack {
            Circle()
                .fill(stageColor.opacity(0.15))
                .frame(width: 44, height: 44)
            Text(stageEmoji)
                .font(.system(size: 22))
        }
    }

    private var runInfo: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(run.finalStage.displayName)
                    .font(AppFonts.heading(15))
                    .foregroundColor(AppColors.textPrimary)
                if isPersonalBest {
                    Text("PB")
                        .font(AppFonts.caption(10))
                        .foregroundColor(AppColors.accent)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(AppColors.accent.opacity(0.15))
                        .cornerRadius(6)
                }
            }
            Text("\(run.cardsPlayed) cards · \(formattedDate)")
                .font(AppFonts.caption(12))
                .foregroundColor(AppColors.textMuted)
        }
    }

    private var scoreBlock: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("\(run.finalScore)")
                .font(AppFonts.mono(22))
                .foregroundColor(AppColors.textPrimary)
            Text("pts")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
        }
    }

    private var stageColor: Color {
        switch run.finalStage {
        case .street:    return AppColors.textSecondary
        case .localClub: return AppColors.skillColor
        case .academy:   return AppColors.primary
        case .proClub:   return AppColors.accent
        case .stardom:   return AppColors.fameColor
        }
    }

    private var stageEmoji: String {
        switch run.finalStage {
        case .street:    return "🏃"
        case .localClub: return "⚽"
        case .academy:   return "🏋️"
        case .proClub:   return "🏆"
        case .stardom:   return "⭐"
        }
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .short
        return f.string(from: run.date)
    }
}

struct RunDetailView: View {
    let run: RunRecord
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: AppSpacing.lg) {
                        headerCard
                        resourceCard
                        infoCard
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("Run Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(AppColors.primary)
                }
            }
            .toolbarBackground(AppColors.background, for: .navigationBar)
        }
    }

    private var headerCard: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(stageEmoji)
                .font(.system(size: 56))
            Text(run.finalStage.displayName.uppercased())
                .font(AppFonts.caption(13))
                .foregroundColor(AppColors.textSecondary)
                .tracking(3)
            Text("\(run.finalScore)")
                .font(AppFonts.display(64))
                .foregroundColor(AppColors.textPrimary)
            Text("points")
                .font(AppFonts.body(14))
                .foregroundColor(AppColors.textMuted)
            Text("\"\(run.endReason)\"")
                .font(AppFonts.body(14))
                .foregroundColor(AppColors.textSecondary)
                .italic()
                .multilineTextAlignment(.center)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xl)
        .background(AppColors.surface)
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.06), radius: 14, y: 4)
    }

    private var resourceCard: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("FINAL RESOURCES")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            ResourceBar(label: "Skill",  value: run.finalResources.skill,  color: AppColors.skillColor,  icon: .skill)
            ResourceBar(label: "Fame",   value: run.finalResources.fame,   color: AppColors.fameColor,   icon: .fame)
            ResourceBar(label: "Money",  value: run.finalResources.money,  color: AppColors.moneyColor,  icon: .money)
            ResourceBar(label: "Morale", value: run.finalResources.morale, color: AppColors.moraleColor, icon: .morale)
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 10, y: 3)
    }

    private var infoCard: some View {
        VStack(spacing: AppSpacing.sm) {
            infoRow(label: "Date", value: formattedDate)
            Divider().background(AppColors.cardBorder)
            infoRow(label: "Cards Played", value: "\(run.cardsPlayed)")
            Divider().background(AppColors.cardBorder)
            infoRow(label: "Stage Reached", value: run.finalStage.displayName)
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 10, y: 3)
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(AppFonts.body(15))
                .foregroundColor(AppColors.textSecondary)
            Spacer()
            Text(value)
                .font(AppFonts.heading(15))
                .foregroundColor(AppColors.textPrimary)
        }
    }

    private var stageEmoji: String {
        switch run.finalStage {
        case .street: return "🏃"
        case .localClub: return "⚽"
        case .academy: return "🏋️"
        case .proClub: return "🏆"
        case .stardom: return "⭐"
        }
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .long
        f.timeStyle = .short
        return f.string(from: run.date)
    }
}
