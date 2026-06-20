import SwiftUI

/// Hidden dev screen for generating App Store screenshots.
/// Navigate here from Settings by tapping the version label 5 times.
struct AppStoreScreenshotsView: View {
    @State private var current: Int
    let total = 6

    init(startScreen: Int = 0) {
        _current = State(initialValue: startScreen)
    }

    var body: some View {
        ZStack {
            screens[current]
                .id(current)
                .transition(.opacity)

            VStack {
                Spacer()
                HStack(spacing: 12) {
                    Button {
                        withAnimation { current = max(0, current - 1) }
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white.opacity(0.8))
                    }

                    Text("\(current + 1) / \(total)")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.7))

                    Button {
                        withAnimation { current = min(total - 1, current + 1) }
                    } label: {
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 36))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .statusBarHidden(true)
    }

    private var screens: [AnyView] {
        [
            AnyView(Screenshot1()),
            AnyView(Screenshot2()),
            AnyView(Screenshot3()),
            AnyView(Screenshot4()),
            AnyView(Screenshot5()),
            AnyView(Screenshot6()),
        ]
    }
}

// MARK: - Shared helpers

private struct ScreenBase<Content: View>: View {
    let gradient: [Color]
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            content()
        }
    }
}

private struct Headline: View {
    let top: String
    let bold: String
    var light = false

    var body: some View {
        VStack(spacing: 6) {
            Text(top)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(light ? .white.opacity(0.7) : Color(hex: "#16A34A"))
                .tracking(1.5)
                .textCase(.uppercase)
            Text(bold)
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundColor(light ? .white : Color(hex: "#0F172A"))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
    }
}

private struct MockResourceBar: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color(hex: "#475569"))
                Spacer()
                Text("\(Int(value))")
                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(hex: "#0F172A"))
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(hex: "#F1F5F9"))
                    Capsule().fill(color).frame(width: g.size.width * value / 100)
                }
            }
            .frame(height: 7)
        }
    }
}

// MARK: - Screenshot 1: Hero / Home

private struct Screenshot1: View {
    var body: some View {
        ScreenBase(gradient: [Color(hex: "#0A1628"), Color(hex: "#0D2A1A"), Color(hex: "#132B0E")]) {
            VStack(spacing: 0) {
                Spacer()

                Image("ball_hero")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 160)
                    .shadow(color: Color(hex: "#16A34A").opacity(0.4), radius: 40, y: 10)

                VStack(spacing: 10) {
                    Text("STREET TO STADIUM")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .tracking(1)
                    Text("Football Career RPG")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.top, 20)

                Spacer().frame(height: 40)

                VStack(spacing: 14) {
                    screenshotMenuButton(title: "Start Run", icon: "play.fill", primary: true)
                    screenshotMenuButton(title: "Daily Challenge", icon: "flame.fill", primary: false)
                }
                .padding(.horizontal, 32)

                Spacer()

                Text("Your football story starts here.")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.45))
                    .padding(.bottom, 36)
            }
        }
    }

    func screenshotMenuButton(title: String, icon: String, primary: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
            Text(title)
                .font(.system(size: 17, weight: .bold))
        }
        .foregroundColor(primary ? .white : Color(hex: "#16A34A"))
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(primary ? Color(hex: "#16A34A") : Color.white.opacity(0.08))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(primary ? Color.clear : Color.white.opacity(0.15), lineWidth: 1))
    }
}

// MARK: - Screenshot 2: Card swipe

private struct Screenshot2: View {
    var body: some View {
        ScreenBase(gradient: [Color(hex: "#F8FAFC"), Color(hex: "#EFF6FF")]) {
            VStack(spacing: 0) {
                Spacer().frame(height: 60)

                Headline(top: "Swipe to decide", bold: "Every choice\nshapes your career")
                    .padding(.horizontal, 24)

                Spacer().frame(height: 32)

                ZStack {
                    // Back card
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                        .frame(width: 300, height: 380)
                        .shadow(color: Color(hex: "#0F172A").opacity(0.06), radius: 20, y: 8)
                        .offset(x: 12, y: 12)
                        .rotationEffect(.degrees(4))

                    // Main card
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 8) {
                            Circle().fill(Color(hex: "#16A34A").opacity(0.15))
                                .frame(width: 40, height: 40)
                                .overlay(Image(systemName: "whistle.fill")
                                    .foregroundColor(Color(hex: "#16A34A")).font(.system(size: 18)))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Coach Marcus")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(Color(hex: "#0F172A"))
                                Text("Pro Club · Day 34")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#94A3B8"))
                            }
                        }

                        Text("\"You have what it takes, but you're not pushing hard enough. Join the elite training camp — it'll be brutal, but it'll make you.\"")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color(hex: "#0F172A"))
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer()

                        HStack(spacing: 8) {
                            impactChip(label: "Skill", value: "+15", color: Color(hex: "#1D4ED8"))
                            impactChip(label: "Morale", value: "−10", color: Color(hex: "#DC2626"))
                        }
                    }
                    .padding(24)
                    .frame(width: 300, height: 380)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(color: Color(hex: "#0F172A").opacity(0.12), radius: 24, y: 10)
                }

                Spacer().frame(height: 28)

                HStack(spacing: 40) {
                    swipeHint(icon: "arrow.left", label: "Decline", color: Color(hex: "#DC2626"))
                    swipeHint(icon: "arrow.right", label: "Accept", color: Color(hex: "#16A34A"))
                }

                Spacer()
            }
        }
    }

    func impactChip(label: String, value: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Text(value)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(Color(hex: "#64748B"))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }

    func swipeHint(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Circle().fill(color.opacity(0.12)).frame(width: 48, height: 48)
                .overlay(Image(systemName: icon).foregroundColor(color).font(.system(size: 18, weight: .semibold)))
            Text(label).font(.system(size: 13, weight: .semibold)).foregroundColor(color)
        }
    }
}

// MARK: - Screenshot 3: Resources / Stats

private struct Screenshot3: View {
    var body: some View {
        ScreenBase(gradient: [Color(hex: "#F8FAFC"), Color(hex: "#F0FDF4")]) {
            VStack(spacing: 0) {
                Spacer().frame(height: 60)
                Headline(top: "Manage 4 resources", bold: "Balance is\neverything")
                    .padding(.horizontal, 24)
                Spacer().frame(height: 36)

                VStack(spacing: 16) {
                    resourceCard(label: "Skill", icon: "figure.run", value: 78,
                                 color: Color(hex: "#1D4ED8"), desc: "Your footballing ability")
                    resourceCard(label: "Fame", icon: "star.fill", value: 55,
                                 color: Color(hex: "#6D28D9"), desc: "Your public reputation")
                    resourceCard(label: "Money", icon: "banknote.fill", value: 42,
                                 color: Color(hex: "#059669"), desc: "Financial stability")
                    resourceCard(label: "Morale", icon: "heart.fill", value: 30,
                                 color: Color(hex: "#D97706"), desc: "Mental wellbeing")
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 24)

                Text("⚠️  Morale getting low — choose carefully")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#D97706"))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(hex: "#D97706").opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal, 24)

                Spacer()
            }
        }
    }

    func resourceCard(label: String, icon: String, value: Double, color: Color, desc: String) -> some View {
        HStack(spacing: 14) {
            Circle().fill(color.opacity(0.12)).frame(width: 44, height: 44)
                .overlay(Image(systemName: icon).foregroundColor(color).font(.system(size: 18)))
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(label).font(.system(size: 14, weight: .bold)).foregroundColor(Color(hex: "#0F172A"))
                    Spacer()
                    Text("\(Int(value))").font(.system(size: 14, weight: .bold, design: .monospaced)).foregroundColor(color)
                }
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Color(hex: "#F1F5F9"))
                        Capsule().fill(color).frame(width: g.size.width * value / 100)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color(hex: "#0F172A").opacity(0.04), radius: 8, y: 2)
    }
}

// MARK: - Screenshot 4: Career stages

private struct Screenshot4: View {
    private let stages: [(String, String, String, Color)] = [
        ("🏃", "The Street",   "Where legends begin",   Color(hex: "#64748B")),
        ("⚽", "Local Club",   "First jersey, first kit", Color(hex: "#16A34A")),
        ("🏋️", "Academy",      "Scouts are watching",    Color(hex: "#2563EB")),
        ("🏆", "Pro Club",     "The big leagues",        Color(hex: "#9333EA")),
        ("⭐", "Stardom",      "Global football icon",   Color(hex: "#F59E0B")),
    ]

    var body: some View {
        ScreenBase(gradient: [Color(hex: "#0A1628"), Color(hex: "#0D2A1A")]) {
            VStack(spacing: 0) {
                Spacer().frame(height: 56)
                Headline(top: "5 career stages", bold: "Rise from the\nstreet to the top", light: true)
                    .padding(.horizontal, 24)
                Spacer().frame(height: 32)

                VStack(spacing: 10) {
                    ForEach(stages, id: \.0) { emoji, name, desc, color in
                        HStack(spacing: 14) {
                            ZStack {
                                Circle().fill(color.opacity(0.2)).frame(width: 46, height: 46)
                                Text(emoji).font(.system(size: 22))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name).font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                                Text(desc).font(.system(size: 13)).foregroundColor(.white.opacity(0.55))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(color)
                        }
                        .padding(14)
                        .background(Color.white.opacity(0.06))
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.2), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }
}

// MARK: - Screenshot 5: Daily Challenge

private struct Screenshot5: View {
    var body: some View {
        ScreenBase(gradient: [Color(hex: "#1A0A0A"), Color(hex: "#3B0A0A"), Color(hex: "#1A0A0A")]) {
            VStack(spacing: 0) {
                Spacer().frame(height: 56)

                VStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 52))
                        .foregroundColor(Color(hex: "#EF4444"))
                        .shadow(color: Color(hex: "#EF4444").opacity(0.5), radius: 20)
                    Text("DAILY CHALLENGE")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(Color(hex: "#EF4444"))
                        .tracking(3)
                    Text("Hungry & Broke")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    Text("Today's special scenario")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 32)

                VStack(spacing: 12) {
                    challengeRow(icon: "exclamationmark.triangle.fill", color: Color(hex: "#EF4444"),
                                 text: "Start with only 5 Money")
                    challengeRow(icon: "chart.line.uptrend.xyaxis", color: Color(hex: "#F59E0B"),
                                 text: "1.5× score multiplier")
                    challengeRow(icon: "star.fill", color: Color(hex: "#F59E0B"),
                                 text: "Beat your personal best")
                }
                .padding(.horizontal, 24)

                Spacer().frame(height: 28)

                Text("A new challenge appears every day.")
                    .font(.system(size: 15))
                    .foregroundColor(.white.opacity(0.4))

                Spacer()
            }
        }
    }

    func challengeRow(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
            Text(text).font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.07))
        .cornerRadius(14)
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.2), lineWidth: 1))
    }
}

// MARK: - Screenshot 6: Rewards / Achievements

private struct Screenshot6: View {
    private let medals: [(String, String, Bool)] = [
        ("Football Legend", "Reach Stardom", true),
        ("Hall of Fame",    "Score 1000 points", true),
        ("Card Shark",      "Play 50 cards", true),
        ("Never Give Up",   "Complete 5 runs", true),
        ("Double Legend",   "Reach Stardom twice", false),
        ("Centurion",       "Play 100 cards", false),
    ]

    var body: some View {
        ScreenBase(gradient: [Color(hex: "#F8FAFC"), Color(hex: "#FFFBEB")]) {
            VStack(spacing: 0) {
                Spacer().frame(height: 56)
                Headline(top: "50+ achievements", bold: "Unlock your\nfootball legacy")
                    .padding(.horizontal, 24)
                Spacer().frame(height: 28)

                VStack(spacing: 8) {
                    ForEach(medals, id: \.0) { title, desc, unlocked in
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(unlocked ? Color(hex: "#F59E0B").opacity(0.15) : Color(hex: "#F1F5F9"))
                                    .frame(width: 44, height: 44)
                                Text(unlocked ? "🥇" : "🔒")
                                    .font(.system(size: unlocked ? 22 : 16))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(title)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(unlocked ? Color(hex: "#0F172A") : Color(hex: "#94A3B8"))
                                Text(desc)
                                    .font(.system(size: 12))
                                    .foregroundColor(Color(hex: "#94A3B8"))
                            }
                            Spacer()
                            if unlocked {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color(hex: "#F59E0B"))
                                    .font(.system(size: 18))
                            }
                        }
                        .padding(14)
                        .background(Color.white)
                        .cornerRadius(14)
                        .overlay(RoundedRectangle(cornerRadius: 14)
                            .stroke(unlocked ? Color(hex: "#F59E0B").opacity(0.25) : Color(hex: "#E2E8F0"), lineWidth: 1))
                        .shadow(color: Color(hex: "#0F172A").opacity(0.04), radius: 4, y: 2)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }
}

#Preview { AppStoreScreenshotsView() }
