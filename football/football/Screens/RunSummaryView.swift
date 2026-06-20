import SwiftUI
import UIKit

struct RunSummaryView: View {
    @ObservedObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss
    var onMainMenu: (() -> Void)? = nil
    @State private var animateScore = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: AppSpacing.xl) {
                Spacer()

                outcomeHeader
                finalScoreDisplay
                stageReached
                resourceSummary
                statsRow

                Spacer()

                actionButtons
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.xl)
            }
        }
        .onAppear { withAnimation(.spring().delay(0.3)) { animateScore = true } }
    }

    private var outcomeHeader: some View {
        VStack(spacing: AppSpacing.sm) {
            Text(engine.state.isWon ? "⚽ LEGEND" : "GAME OVER")
                .font(AppFonts.display(36))
                .foregroundColor(engine.state.isWon ? AppColors.primary : AppColors.danger)

            Text(engine.state.gameOverReason)
                .font(AppFonts.body(15))
                .foregroundColor(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppSpacing.xl)
        }
    }

    private var finalScoreDisplay: some View {
        VStack(spacing: 4) {
            Text("FINAL SCORE")
                .font(AppFonts.caption(12))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
            Text("\(animateScore ? engine.state.score : 0)")
                .font(AppFonts.display(72))
                .foregroundColor(AppColors.textPrimary)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.3), value: animateScore)

            if engine.state.score == engine.persistence.bestScore && engine.state.score > 0 {
                Text("NEW BEST!")
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.accent)
                    .tracking(3)
                    .opacity(animateScore ? 1 : 0)
                    .animation(.easeIn.delay(0.8), value: animateScore)
            }
        }
    }

    private var stageReached: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "trophy.fill")
                .foregroundColor(AppColors.accent)
            Text("Reached \(engine.state.currentStage.displayName)")
                .font(AppFonts.heading(16))
                .foregroundColor(AppColors.textPrimary)
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
    }

    private var resourceSummary: some View {
        let r = engine.state.resources
        return VStack(spacing: AppSpacing.sm) {
            Text("FINAL STATS")
                .font(AppFonts.caption(10))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
            VStack(spacing: AppSpacing.sm) {
                ResourceBar(label: "Skill",  value: r.skill,  color: AppColors.skillColor,  icon: .skill)
                ResourceBar(label: "Fame",   value: r.fame,   color: AppColors.fameColor,   icon: .fame)
                ResourceBar(label: "Money",  value: r.money,  color: AppColors.moneyColor,  icon: .money)
                ResourceBar(label: "Morale", value: r.morale, color: AppColors.moraleColor, icon: .morale)
            }
        }
        .padding(AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 10, y: 3)
        .padding(.horizontal, AppSpacing.md)
    }

    private var statsRow: some View {
        HStack(spacing: AppSpacing.md) {
            statPill(value: "\(engine.state.cardsPlayed)", label: "Cards")
            Divider().frame(height: 30).background(AppColors.cardBorder)
            statPill(value: engine.state.currentStage.displayName, label: "Stage")
            Divider().frame(height: 30).background(AppColors.cardBorder)
            statPill(value: "\(engine.persistence.totalRuns)", label: "Total Runs")
        }
        .padding(.horizontal, AppSpacing.xl)
    }

    private func statPill(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(AppFonts.heading(16))
                .foregroundColor(AppColors.textPrimary)
            Text(label)
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private var actionButtons: some View {
        VStack(spacing: AppSpacing.sm) {
            PrimaryButton(title: "Play Again", icon: "play.fill") {
                engine.startNewRun()
                dismiss()
            }

            HStack(spacing: AppSpacing.sm) {
                PrimaryButton(title: "Main Menu", icon: "house.fill", style: .outlined) {
                    onMainMenu?()
                }

                ShareLink(item: shareImage(), preview: SharePreview("My Run — \(engine.state.score) pts", image: shareImage())) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.primary)
                        .frame(width: 50, height: 50)
                        .background(AppColors.surface)
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.primary.opacity(0.3), lineWidth: 1.5))
                }
                .buttonStyle(.plain)
            }
        }
    }

    @MainActor
    private func shareImage() -> Image {
        let renderer = ImageRenderer(content: shareCard)
        renderer.scale = 3.0
        if let uiImage = renderer.uiImage {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "photo")
    }

    private var shareCard: some View {
        VStack(spacing: 16) {
            Text("STREET TO STADIUM")
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(3)

            Text("\(engine.state.score)")
                .font(AppFonts.display(64))
                .foregroundColor(AppColors.textPrimary)

            Text("pts · \(engine.state.currentStage.displayName)")
                .font(AppFonts.heading(16))
                .foregroundColor(AppColors.textSecondary)

            HStack(spacing: 20) {
                shareStatPill("SKILL",  engine.state.resources.skill,  AppColors.skillColor)
                shareStatPill("FAME",   engine.state.resources.fame,   AppColors.fameColor)
                shareStatPill("MONEY",  engine.state.resources.money,  AppColors.moneyColor)
                shareStatPill("MORALE", engine.state.resources.morale, AppColors.moraleColor)
            }
        }
        .padding(24)
        .background(AppColors.background)
        .frame(width: 320)
    }

    private func shareStatPill(_ label: String, _ value: Int, _ color: Color) -> some View {
        VStack(spacing: 3) {
            Text("\(value)")
                .font(AppFonts.mono(18))
                .foregroundColor(color)
            Text(label)
                .font(AppFonts.caption(9))
                .foregroundColor(AppColors.textMuted)
                .tracking(0.5)
        }
    }
}
