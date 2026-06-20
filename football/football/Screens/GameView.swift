import SwiftUI

struct GameView: View {
    @ObservedObject var engine: GameEngine
    @Environment(\.dismiss) private var dismiss
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @State private var dragOffset: CGSize = .zero
    @State private var showSummary = false
    @State private var stageToast: String? = nil
    @State private var isSwiping = false
    @State private var cardEntryScale: CGFloat = 0.9
    @State private var cardEntryY: CGFloat = 28

    private var dragProgress: CGFloat {
        min(abs(dragOffset.width) / 110, 1.0)
    }

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            // Background reacts subtly to swipe direction
            dragTintLayer.ignoresSafeArea()

            VStack(spacing: 0) {
                stageHeader
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.md)

                resourceBars
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.top, AppSpacing.lg)

                Spacer()

                if let card = engine.currentCard {
                    cardStack(card: card)
                        .scaleEffect(cardEntryScale)
                        .offset(y: cardEntryY)
                } else {
                    ProgressView().tint(AppColors.primary)
                }

                Spacer()

                swipeHints
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.bottom, AppSpacing.xxl)
            }

            if let toast = stageToast {
                stageToastView(text: toast)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                triggerCardEntrance()
            }
        }
        .onChange(of: engine.state.isGameOver) { isGameOver in
            if isGameOver { showSummary = true }
        }
        .onChange(of: engine.justUnlockedStage) { stage in
            if let s = stage {
                stageToast = "Promoted to \(s.displayName)"
                SoundService.shared.playStageUp()
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { stageToast = nil }
            }
        }
        .fullScreenCover(isPresented: $showSummary) {
            RunSummaryView(engine: engine, onMainMenu: {
                showSummary = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { dismiss() }
            })
        }
    }

    // MARK: - Background tint

    @ViewBuilder
    private var dragTintLayer: some View {
        let dx = dragOffset.width
        if dx > 10 {
            AppColors.primary.opacity(min(Double(dx) / 700, 0.06))
        } else if dx < -10 {
            AppColors.danger.opacity(min(Double(-dx) / 700, 0.06))
        } else {
            Color.clear
        }
    }

    // MARK: - Header

    private var stageHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(engine.state.currentStage.displayName.uppercased())
                        .font(AppFonts.caption(11))
                        .foregroundColor(AppColors.primary)
                        .tracking(2.5)
                    if engine.state.isDailyChallenge {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 10))
                            .foregroundColor(AppColors.danger)
                    }
                }
                HStack(spacing: 5) {
                    Text("Score: \(engine.state.score)")
                        .font(AppFonts.heading(22))
                        .foregroundColor(AppColors.textPrimary)
                    if engine.state.scoreMultiplier > 1.0 {
                        Text("\(String(format: "%.1f", engine.state.scoreMultiplier))×")
                            .font(AppFonts.caption(11))
                            .foregroundColor(AppColors.primary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(AppColors.primary.opacity(0.1))
                            .cornerRadius(6)
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("CARDS")
                    .font(AppFonts.caption(11))
                    .foregroundColor(AppColors.textMuted)
                    .tracking(1)
                Text("\(engine.state.cardsPlayed)")
                    .font(AppFonts.mono(22))
                    .foregroundColor(AppColors.textSecondary)
            }
        }
    }

    // MARK: - Resource bars

    private var resourceBars: some View {
        let r = engine.state.resources
        return HStack(spacing: AppSpacing.sm) {
            resourceCell(icon: .skill,  label: "SKILL",  value: r.skill,  color: AppColors.skillColor)
            resourceCell(icon: .fame,   label: "FAME",   value: r.fame,   color: AppColors.fameColor)
            resourceCell(icon: .money,  label: "MONEY",  value: r.money,  color: AppColors.moneyColor)
            resourceCell(icon: .morale, label: "MORALE", value: r.morale, color: AppColors.moraleColor)
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.md)
        .background(AppColors.surface)
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
        .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 8, y: 2)
    }

    private func resourceCell(icon: ResourceIcon, label: String, value: Int, color: Color) -> some View {
        VStack(spacing: 5) {
            Image(icon.rawValue)
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)

            Text(label)
                .font(AppFonts.caption(9))
                .foregroundColor(AppColors.textMuted)
                .tracking(0.5)

            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.surfaceSunken)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(value <= 20 ? AppColors.danger : color)
                        .frame(height: geo.size.height * CGFloat(value) / 100)
                        .animation(.spring(response: 0.4), value: value)
                }
            }
            .frame(height: 40)

            Text("\(value)")
                .font(AppFonts.mono(11))
                .foregroundColor(value <= 20 ? AppColors.danger : color)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Card stack

    private func cardStack(card: Card) -> some View {
        VStack(spacing: 0) {
            characterChip(card.character)
                .padding(.bottom, AppSpacing.sm)

            cardBody(card: card)
                // Z tilt + Y perspective — feels like lifting a real card
                .rotationEffect(.degrees(Double(dragOffset.width) / 22))
                .rotation3DEffect(.degrees(Double(dragOffset.width) / 14), axis: (x: 0, y: 1, z: 0))
                .offset(x: dragOffset.width, y: dragOffset.height / 5)
                .shadow(color: cardShadowColor, radius: 12 + dragProgress * 20, y: 6 + dragProgress * 12)
                .gesture(swipeGesture(card: card))

            choiceLabels(card: card)
                .padding(.top, AppSpacing.md)
                .opacity(abs(dragOffset.width) < 8 ? 0 : 1)
                .animation(.easeOut(duration: 0.12), value: abs(dragOffset.width) > 8)
        }
        .padding(.horizontal, AppSpacing.md)
    }

    private func characterChip(_ name: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: characterIcon(for: name))
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(AppColors.accent)
            Text(name.uppercased())
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.accent)
                .tracking(2)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.xs)
        .background(AppColors.accent.opacity(0.08))
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppColors.accent.opacity(0.2), lineWidth: 1))
    }

    private func characterIcon(for name: String) -> String {
        let n = name.lowercased()
        if n.contains("coach")      { return "whistle.fill" }
        if n.contains("scout")      { return "binoculars.fill" }
        if n.contains("agent")      { return "briefcase.fill" }
        if n.contains("mom") || n.contains("mother") || n.contains("family") { return "house.fill" }
        if n.contains("rival")      { return "figure.run" }
        if n.contains("friend") || n.contains("miguel") { return "person.2.fill" }
        if n.contains("journalist") || n.contains("jordan") { return "newspaper.fill" }
        if n.contains("doctor") || n.contains("dr.") { return "cross.case.fill" }
        if n.contains("brand") || n.contains("sponsor") { return "bag.fill" }
        if n.contains("teammate") || n.contains("marco") { return "person.3.fill" }
        if n.contains("fan")        { return "star.fill" }
        if n.contains("board") || n.contains("director") { return "building.2.fill" }
        return "person.fill"
    }

    private func cardBody(card: Card) -> some View {
        let isGolden = card.rarity == .golden
        return ZStack {
            // Golden background shimmer
            if isGolden {
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#FFF8E7"), Color(hex: "#FFF3CD"), Color(hex: "#FFF8E7")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            } else {
                // Card surface
                RoundedRectangle(cornerRadius: 24)
                    .fill(AppColors.surface)
            }

            // Border
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    isGolden
                        ? (dragProgress > 0.08 ? cardBorderColor : Color(hex: "#D4A017").opacity(0.6))
                        : cardBorderColor,
                    lineWidth: isGolden ? 2 : (dragProgress > 0.08 ? 1.5 : 1)
                )

            // Direction color wash
            RoundedRectangle(cornerRadius: 24)
                .fill(dragColorOverlay)
                .opacity(dragProgress * 0.10)

            // Golden badge
            if isGolden && dragOffset.width == .zero {
                VStack {
                    HStack {
                        Spacer()
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9))
                            Text("GOLDEN")
                                .font(AppFonts.caption(9))
                                .tracking(1)
                        }
                        .foregroundColor(Color(hex: "#92400E"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(hex: "#D4A017").opacity(0.2))
                        .cornerRadius(8)
                        .padding(12)
                    }
                    Spacer()
                }
            }

            // Card text
            Text(card.text)
                .font(AppFonts.body(18))
                .foregroundColor(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(AppSpacing.xl)

            // Choice stamp — appears on card face as you drag
            stampOverlay(card: card)
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(0.72, contentMode: .fit)
    }

    // MARK: - Stamp overlay (choice label appears on card during drag)

    private func stampOverlay(card: Card) -> some View {
        ZStack {
            if dragOffset.width > 8 {
                stampBadge(
                    text: card.right.label,
                    color: AppColors.primary,
                    angle: -16,
                    alignment: .topLeading
                )
                .opacity(min(Double(dragProgress) * 1.4, 1.0))
            }
            if dragOffset.width < -8 {
                stampBadge(
                    text: card.left.label,
                    color: AppColors.danger,
                    angle: 16,
                    alignment: .topTrailing
                )
                .opacity(min(Double(dragProgress) * 1.4, 1.0))
            }
        }
    }

    private func stampBadge(text: String, color: Color, angle: Double, alignment: Alignment) -> some View {
        Text(text.uppercased())
            .font(AppFonts.display(22))
            .foregroundColor(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(color, lineWidth: 2.5)
            )
            .rotationEffect(.degrees(angle))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
            .padding(28)
    }

    // MARK: - Dynamic colors

    private var cardBorderColor: Color {
        let dx = dragOffset.width
        if dx > 16 { return AppColors.primary.opacity(0.3 + dragProgress * 0.55) }
        if dx < -16 { return AppColors.danger.opacity(0.3 + dragProgress * 0.55) }
        return AppColors.cardBorder
    }

    private var cardShadowColor: Color {
        if let card = engine.currentCard, card.rarity == .golden {
            if dragOffset.width > 10 { return AppColors.primary.opacity(0.20 + dragProgress * 0.20) }
            if dragOffset.width < -10 { return AppColors.danger.opacity(0.20 + dragProgress * 0.20) }
            return Color(hex: "#D4A017").opacity(0.20)
        }
        if dragOffset.width > 10 { return AppColors.primary.opacity(0.15 + dragProgress * 0.18) }
        if dragOffset.width < -10 { return AppColors.danger.opacity(0.15 + dragProgress * 0.18) }
        return Color(hex: "#0F172A").opacity(0.07)
    }

    private var dragColorOverlay: Color {
        dragOffset.width >= 0 ? AppColors.primary : AppColors.danger
    }

    // MARK: - Choice labels

    private func choiceLabels(card: Card) -> some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 12, weight: .bold))
                Text(card.left.label)
                    .font(AppFonts.caption(13))
            }
            .foregroundColor(dragOffset.width < -10 ? AppColors.danger : AppColors.textMuted)

            Spacer()

            HStack(spacing: 5) {
                Text(card.right.label)
                    .font(AppFonts.caption(13))
                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .bold))
            }
            .foregroundColor(dragOffset.width > 10 ? AppColors.primary : AppColors.textMuted)
        }
    }

    private var swipeHints: some View {
        HStack {
            HStack(spacing: 5) {
                Image(systemName: "hand.point.left")
                    .font(.system(size: 13))
                Text("Swipe left")
                    .font(AppFonts.caption(12))
            }
            .foregroundColor(AppColors.textMuted.opacity(0.6))

            Spacer()

            HStack(spacing: 5) {
                Text("Swipe right")
                    .font(AppFonts.caption(12))
                Image(systemName: "hand.point.right")
                    .font(.system(size: 13))
            }
            .foregroundColor(AppColors.textMuted.opacity(0.6))
        }
    }

    // MARK: - Gesture + physics

    private func swipeGesture(card: Card) -> some Gesture {
        DragGesture()
            .onChanged { value in
                guard !isSwiping else { return }
                dragOffset = value.translation
            }
            .onEnded { value in
                guard !isSwiping else { return }
                let threshold: CGFloat = 100
                if value.translation.width < -threshold {
                    let positive = netDelta(card.left.effects) >= 0
                    flyOut(direction: -1, positiveOutcome: positive) { engine.applyChoice(card.left) }
                } else if value.translation.width > threshold {
                    let positive = netDelta(card.right.effects) >= 0
                    flyOut(direction: 1, positiveOutcome: positive) { engine.applyChoice(card.right) }
                } else {
                    // Spring snap back
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.62)) {
                        dragOffset = .zero
                    }
                }
            }
    }

    private func netDelta(_ e: ResourceEffects) -> Int {
        (e.skill ?? 0) + (e.fame ?? 0) + (e.money ?? 0) + (e.morale ?? 0)
    }

    // Card flies in an arc, new card springs in from below
    private func flyOut(direction: CGFloat, positiveOutcome: Bool = true,
                        completion: @escaping () -> Void) {
        isSwiping = true
        if hapticsEnabled { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
        SoundService.shared.playSwipe()

        withAnimation(.easeIn(duration: 0.27)) {
            dragOffset = CGSize(width: direction * 620, height: -65)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.27) {
            dragOffset = .zero
            let wasGolden = engine.currentCard?.rarity == .golden
            completion()
            isSwiping = false
            triggerCardEntrance()

            if engine.state.isGameOver {
                if engine.state.isWon {
                    SoundService.shared.playWin()
                } else {
                    SoundService.shared.playGameOver()
                }
            } else if wasGolden {
                SoundService.shared.playGoldenCard()
            } else if positiveOutcome {
                SoundService.shared.playPositive()
            } else {
                SoundService.shared.playNegative()
            }
        }
    }

    private func triggerCardEntrance() {
        cardEntryScale = 0.88
        cardEntryY = 28
        withAnimation(.spring(response: 0.46, dampingFraction: 0.70)) {
            cardEntryScale = 1.0
            cardEntryY = 0
        }
    }

    // MARK: - Toast

    private func stageToastView(text: String) -> some View {
        VStack {
            Spacer()
            Text(text)
                .font(AppFonts.heading(15))
                .foregroundColor(.white)
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.sm + 4)
                .background(AppColors.primary)
                .cornerRadius(30)
                .shadow(color: AppColors.primary.opacity(0.25), radius: 16)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, 120)
        }
        .animation(.spring(response: 0.4), value: stageToast)
    }
}
