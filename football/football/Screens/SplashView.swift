import SwiftUI

struct SplashView: View {
    @Binding var isFinished: Bool
    @State private var ballScale: CGFloat = 0.3
    @State private var ballOpacity: Double = 0
    @State private var titleOffset: CGFloat = 40
    @State private var titleOpacity: Double = 0
    @State private var taglineOpacity: Double = 0
    @State private var progressWidth: CGFloat = 0

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            backgroundGlow

            VStack(spacing: AppSpacing.lg) {
                Spacer()

                Text("⚽")
                    .font(.system(size: 90))
                    .scaleEffect(ballScale)
                    .opacity(ballOpacity)

                VStack(spacing: AppSpacing.sm) {
                    Text("STREET TO")
                        .font(AppFonts.display(40))
                        .foregroundColor(AppColors.textPrimary)
                        .tracking(4)
                    Text("STADIUM")
                        .font(AppFonts.display(40))
                        .foregroundColor(AppColors.primary)
                        .tracking(4)
                }
                .offset(y: titleOffset)
                .opacity(titleOpacity)

                Text("Build your football legacy")
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textSecondary)
                    .opacity(taglineOpacity)

                Spacer()

                progressBar
                    .padding(.horizontal, AppSpacing.xxl)
                    .padding(.bottom, AppSpacing.xxl)
            }
        }
        .onAppear { animate() }
    }

    private var backgroundGlow: some View {
        ZStack {
            Circle()
                .fill(AppColors.primary.opacity(0.10))
                .frame(width: 560, height: 560)
                .blur(radius: 80)
                .offset(y: -120)
            Circle()
                .fill(AppColors.accent.opacity(0.06))
                .frame(width: 340, height: 340)
                .blur(radius: 60)
                .offset(x: 100, y: 180)
        }
        .ignoresSafeArea()
    }

    private var progressBar: some View {
        VStack(spacing: AppSpacing.sm) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.surfaceRaised)
                        .frame(height: 3)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.primary)
                        .frame(width: progressWidth * geo.size.width, height: 3)
                }
            }
            .frame(height: 3)
        }
    }

    private func animate() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2)) {
            ballScale = 1.0
            ballOpacity = 1.0
        }
        withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.5)) {
            titleOffset = 0
            titleOpacity = 1.0
        }
        withAnimation(.easeIn(duration: 0.4).delay(0.9)) {
            taglineOpacity = 1.0
        }
        withAnimation(.easeInOut(duration: 1.4).delay(0.6)) {
            progressWidth = 1.0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeOut(duration: 0.4)) {
                isFinished = true
            }
        }
    }
}

#Preview {
    SplashView(isFinished: .constant(false))
}
