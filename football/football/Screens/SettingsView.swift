import SwiftUI
import StoreKit
import PhotosUI

struct SettingsView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    @Environment(\.dismiss) private var dismiss
    @State private var showResetAlert = false
    @AppStorage("soundEnabled") private var soundEnabled = true
    @AppStorage("hapticsEnabled") private var hapticsEnabled = true
    @AppStorage("playerName") private var playerName = ""

    @State private var photoPickerItem: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var showScreenshots = false
    @State private var versionTapCount = 0

    private let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"

    private var profilePhotoURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile_photo.jpg")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppColors.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: AppSpacing.md) {
                        profileSection
                        gameplaySection
                        communitySection
                        dataSection
                        versionFooter
                    }
                    .padding(AppSpacing.md)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(AppColors.background, for: .navigationBar)
            .alert("Reset All Progress?", isPresented: $showResetAlert) {
                Button("Reset", role: .destructive) { persistence.resetAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will delete all run history and achievements. This cannot be undone.")
            }
            .onAppear(perform: loadProfileImage)
            .onChange(of: photoPickerItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        await MainActor.run { profileImage = uiImage }
                        try? data.write(to: profilePhotoURL)
                    }
                }
            }
        }
    }

    private var profileSection: some View {
        settingsCard(title: "PROFILE") {
            VStack(spacing: AppSpacing.md) {
                PhotosPicker(selection: $photoPickerItem, matching: .images, photoLibrary: .shared()) {
                    ZStack(alignment: .bottomTrailing) {
                        avatarView
                        Image(systemName: "camera.fill")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.white)
                            .padding(7)
                            .background(AppColors.primary)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(AppColors.surface, lineWidth: 2))
                    }
                }
                .buttonStyle(.plain)

                TextField("Your name", text: $playerName)
                    .font(AppFonts.body(16))
                    .foregroundColor(AppColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .submitLabel(.done)
                    .padding(AppSpacing.sm)
                    .background(AppColors.surfaceRaised)
                    .cornerRadius(10)
            }
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.md)
        }
    }

    private var avatarView: some View {
        Group {
            if let img = profileImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    AppColors.surfaceRaised
                    Image(systemName: "person.fill")
                        .font(.system(size: 36))
                        .foregroundColor(AppColors.textMuted)
                }
            }
        }
        .frame(width: 88, height: 88)
        .clipShape(Circle())
        .overlay(Circle().stroke(AppColors.cardBorder, lineWidth: 1))
    }

    private func loadProfileImage() {
        if let data = try? Data(contentsOf: profilePhotoURL),
           let img = UIImage(data: data) {
            profileImage = img
        }
    }

    private var gameplaySection: some View {
        settingsCard(title: "GAMEPLAY") {
            VStack(spacing: 0) {
                assetToggleRow(title: "Sound Effects", assetIcon: "icon_sound", isOn: $soundEnabled)
                Divider().background(AppColors.cardBorder)
                assetToggleRow(title: "Haptic Feedback", assetIcon: "icon_haptics", isOn: $hapticsEnabled)
            }
        }
    }

    private var communitySection: some View {
        settingsCard(title: "COMMUNITY") {
            VStack(spacing: 0) {
                Button { requestReview() } label: {
                    assetActionRowContent(title: "Rate the App", assetIcon: "icon_star")
                }
                .buttonStyle(.plain)
                Divider().background(AppColors.cardBorder)
                ShareLink(item: shareText, subject: Text("Street to Stadium")) {
                    assetActionRowContent(title: "Share with a Friend", assetIcon: "icon_share")
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var dataSection: some View {
        settingsCard(title: "DATA") {
            Button { showResetAlert = true } label: {
                HStack(spacing: AppSpacing.md) {
                    Image("icon_trash")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                    Text("Reset All Progress")
                        .font(AppFonts.body(16))
                        .foregroundColor(AppColors.danger)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppColors.textMuted)
                }
                .padding(AppSpacing.md)
            }
            .buttonStyle(.plain)
        }
    }

    private var versionFooter: some View {
        VStack(spacing: 4) {
            Text("Street to Stadium")
                .font(AppFonts.heading(14))
                .foregroundColor(AppColors.textSecondary)
            Text("Version \(appVersion)")
                .font(AppFonts.caption(12))
                .foregroundColor(AppColors.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.lg)
    }

    private var shareText: String {
        "Building my football legacy in Street to Stadium! My best score: \(persistence.bestScore) pts. Can you beat it?"
    }

    @ViewBuilder
    private func settingsCard(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(title)
                .font(AppFonts.caption(11))
                .foregroundColor(AppColors.textMuted)
                .tracking(2)
            VStack(spacing: 0) {
                content()
            }
            .background(AppColors.surface)
            .cornerRadius(16)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.cardBorder, lineWidth: 1))
            .shadow(color: Color(hex: "#0F172A").opacity(0.05), radius: 10, y: 3)
        }
    }

    private func toggleRow(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .foregroundColor(AppColors.primary)
                .frame(width: 28)
            Text(title)
                .font(AppFonts.body(16))
                .foregroundColor(AppColors.textPrimary)
            Spacer()
            Toggle("", isOn: isOn)
                .tint(AppColors.primary)
                .labelsHidden()
        }
        .padding(AppSpacing.md)
    }

    private func assetToggleRow(title: String, assetIcon: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(assetIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
            Text(title)
                .font(AppFonts.body(16))
                .foregroundColor(AppColors.textPrimary)
            Spacer()
            Toggle("", isOn: isOn)
                .tint(AppColors.primary)
                .labelsHidden()
        }
        .padding(AppSpacing.md)
    }

    private func actionRow(title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            actionRowContent(title: title, icon: icon, color: color)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func actionRowContent(title: String, icon: String, color: Color) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 28)
            Text(title)
                .font(AppFonts.body(16))
                .foregroundColor(title.contains("Reset") ? AppColors.danger : AppColors.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColors.textMuted)
        }
        .padding(AppSpacing.md)
    }

    @ViewBuilder
    private func assetActionRowContent(title: String, assetIcon: String) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(assetIcon)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
            Text(title)
                .font(AppFonts.body(16))
                .foregroundColor(AppColors.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppColors.textMuted)
        }
        .padding(AppSpacing.md)
    }

    private func requestReview() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
}
