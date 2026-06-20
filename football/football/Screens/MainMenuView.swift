import SwiftUI

struct MainMenuView: View {
    @StateObject private var engine = GameEngine()
    @State private var selectedTab: Int
    @State private var showGame: Bool
    @State private var showPositionPicker = false
    @State private var showDailyChallenge = false
    @ObservedObject private var persistence = PersistenceService.shared

    private let autoStartGame: Bool

    init(startTab: Int = 0, autoStartGame: Bool = false) {
        _selectedTab = State(initialValue: startTab)
        _showGame = State(initialValue: autoStartGame)
        self.autoStartGame = autoStartGame
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            homeTab
                .tabItem { Label("Home", systemImage: "house.fill") }
                .tag(0)
            HistoryView()
                .tabItem { Label("History", systemImage: "clock.fill") }
                .tag(1)
            RewardsView()
                .tabItem { Label("Rewards", systemImage: "medal.fill") }
                .tag(2)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .tint(AppColors.primary)
        .onAppear {
            if autoStartGame { engine.startNewRun() }
        }
        .fullScreenCover(isPresented: $showGame) {
            GameView(engine: engine)
        }
        .sheet(isPresented: $showPositionPicker) {
            PositionPickerView {
                engine.startNewRun()
                showGame = true
            }
        }
        .sheet(isPresented: $showDailyChallenge) {
            DailyChallengeView {
                engine.startDailyChallenge()
                showGame = true
            }
        }
    }

    // MARK: - Home tab

    private var homeTab: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            backgroundDecor

            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.lg) {
                    hero
                    statsRow
                    menuButtons
                }
                .padding(.horizontal, AppSpacing.md)
                .padding(.top, AppSpacing.xl)
                .padding(.bottom, AppSpacing.lg)
            }
        }
    }

    // MARK: - Background

    private var backgroundDecor: some View {
        Color.clear
            .ignoresSafeArea()
            .overlay(
                Circle()
                    .fill(AppColors.primary.opacity(0.07))
                    .frame(width: 520, height: 520)
                    .blur(radius: 80)
                    .offset(x: -80, y: -280),
                alignment: .center
            )
            .overlay(
                Circle()
                    .fill(AppColors.accent.opacity(0.05))
                    .frame(width: 380, height: 380)
                    .blur(radius: 60)
                    .offset(x: 160, y: 220),
                alignment: .center
            )
            .clipped()
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: AppSpacing.md) {
            Image("ball_hero")
                .resizable()
                .scaledToFit()
                .frame(width: 130, height: 130)
                .shadow(color: Color(hex: "#0F172A").opacity(0.18), radius: 20, y: 10)

            VStack(spacing: 6) {
                Text("STREET TO STADIUM")
                    .font(AppFonts.display(26))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)

                Text("Build your football legacy")
                    .font(AppFonts.body(15))
                    .foregroundColor(AppColors.textSecondary)
            }
        }
    }

    // MARK: - Stats row

    private var statsRow: some View {
        HStack(spacing: 0) {
            statItem(icon: "icon_star",   value: "\(persistence.bestScore)", label: "Best")
            statDivider
            statItem(icon: "icon_boot",   value: "\(persistence.totalRuns)", label: "Runs")
            statDivider
            statItemSF(icon: "crown.fill", value: "\(persistence.careerPoints)", label: "CP", color: AppColors.accent)
        }
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(18)
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 12, y: 4)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(AppColors.cardBorder)
            .frame(width: 1, height: 40)
    }

    private func statItem(icon: String, value: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(icon).resizable().scaledToFit().frame(width: 22, height: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(AppFonts.heading(18)).foregroundColor(AppColors.textPrimary)
                Text(label).font(AppFonts.caption(10)).foregroundColor(AppColors.textMuted)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func statItemSF(icon: String, value: String, label: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 18, weight: .semibold)).foregroundColor(color)
            VStack(alignment: .leading, spacing: 1) {
                Text(value).font(AppFonts.heading(18)).foregroundColor(AppColors.textPrimary)
                Text(label).font(AppFonts.caption(10)).foregroundColor(AppColors.textMuted)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Buttons

    private var menuButtons: some View {
        VStack(spacing: AppSpacing.sm) {
            PrimaryButton(title: "Start Run", icon: "play.fill") {
                showPositionPicker = true
            }

            dailyChallengeButton

            PrimaryButton(title: "Continue", icon: "arrow.right.circle", style: .outlined) {
                showGame = true
            }
            .opacity(engine.currentCard != nil && !engine.state.isGameOver ? 1 : 0.35)
            .disabled(engine.currentCard == nil || engine.state.isGameOver)
        }
    }

    private var dailyChallengeButton: some View {
        let challenge = DailyChallenge.forDate()
        return Button { showDailyChallenge = true } label: {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: "flame.fill")
                    .foregroundColor(AppColors.danger)
                    .font(.system(size: 16, weight: .semibold))

                Text("Daily Challenge")
                    .font(AppFonts.heading(15))
                    .foregroundColor(AppColors.textPrimary)
                    .lineLimit(1)

                Spacer(minLength: 4)

                VStack(alignment: .trailing, spacing: 1) {
                    Text("TODAY")
                        .font(AppFonts.caption(9))
                        .foregroundColor(AppColors.textMuted)
                        .lineLimit(1)
                    Text(challenge.title)
                        .font(AppFonts.caption(11))
                        .foregroundColor(AppColors.danger)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .frame(maxWidth: 110)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppColors.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.md)
            .background(AppColors.surface)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.danger.opacity(0.2), lineWidth: 1))
            .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MainMenuView()
}
