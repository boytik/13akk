import SwiftUI

struct RootView: View {
    @AppStorage("acq.onboarding_done") private var onboardingDone = false
    @State private var splashDone = false

    var body: some View {
        ZStack {
            MainMenuView()

            if splashDone && !onboardingDone {
                AdaptyOnboardingGate { onboardingDone = true }
                    .transition(.opacity)
                    .zIndex(2)
            }

            if !splashDone {
                SplashView(isFinished: $splashDone)
                    .transition(.opacity)
                    .zIndex(3)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: splashDone)
        .animation(.easeInOut(duration: 0.3), value: onboardingDone)
        .preferredColorScheme(.light)
    }
}

#Preview {
    RootView()
}
