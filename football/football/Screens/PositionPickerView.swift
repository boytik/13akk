import SwiftUI

struct PositionPickerView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    @Environment(\.dismiss) private var dismiss
    var onStart: () -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()
                VStack(spacing: AppSpacing.lg) {
                    Text("Choose your position")
                        .font(AppFonts.heading(20))
                        .foregroundColor(AppColors.textPrimary)
                        .padding(.top, AppSpacing.lg)

                    Text("Your position determines starting resource bonuses.")
                        .font(AppFonts.body(14))
                        .foregroundColor(AppColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppSpacing.lg)

                    VStack(spacing: AppSpacing.sm) {
                        ForEach(PlayerPosition.allCases) { pos in
                            positionRow(pos)
                        }
                    }
                    .padding(.horizontal, AppSpacing.md)

                    Spacer()

                    PrimaryButton(title: "Kick Off", icon: "play.fill") {
                        dismiss()
                        onStart()
                    }
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.bottom, AppSpacing.xl)
                }
            }
            .navigationTitle("Position")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .toolbarBackground(AppColors.background, for: .navigationBar)
        }
    }

    private func positionRow(_ pos: PlayerPosition) -> some View {
        let isSelected = persistence.selectedPosition == pos
        return Button {
            persistence.selectedPosition = pos
        } label: {
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(isSelected ? AppColors.primary.opacity(0.15) : AppColors.surfaceRaised)
                        .frame(width: 48, height: 48)
                    Image(systemName: pos.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(isSelected ? AppColors.primary : AppColors.textMuted)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(pos.displayName)
                        .font(AppFonts.heading(16))
                        .foregroundColor(AppColors.textPrimary)
                    Text(pos.flavour)
                        .font(AppFonts.body(13))
                        .foregroundColor(AppColors.textSecondary)
                }

                Spacer()

                bonusBadges(pos)

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppColors.primary)
                        .font(.system(size: 20))
                }
            }
            .padding(AppSpacing.md)
            .background(AppColors.surface)
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(isSelected ? AppColors.primary.opacity(0.4) : AppColors.cardBorder, lineWidth: isSelected ? 1.5 : 1))
            .shadow(color: Color(hex: "#0F172A").opacity(isSelected ? 0.08 : 0.04), radius: isSelected ? 12 : 6, y: 3)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3), value: isSelected)
    }

    @ViewBuilder
    private func bonusBadges(_ pos: PlayerPosition) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            let bonuses = [
                ("S", pos.bonusSkill, AppColors.skillColor),
                ("F", pos.bonusFame,  AppColors.fameColor),
                ("M", pos.bonusMoney, AppColors.moneyColor),
                ("Mo", pos.bonusMorale, AppColors.moraleColor),
            ].filter { $0.1 != 0 }
            ForEach(Array(bonuses.prefix(2).enumerated()), id: \.offset) { _, b in
                let sign = b.1 > 0 ? "+" : ""
                Text("\(b.0) \(sign)\(b.1)")
                    .font(AppFonts.caption(10))
                    .foregroundColor(b.1 > 0 ? b.2 : AppColors.danger)
            }
        }
    }
}
