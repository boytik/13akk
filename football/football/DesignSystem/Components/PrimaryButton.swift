import SwiftUI

struct PrimaryButton: View {
    let title: String
    var icon: String? = nil
    var style: ButtonStyle = .filled
    let action: () -> Void

    enum ButtonStyle { case filled, outlined, ghost }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                if let icon { Image(systemName: icon) }
                Text(title).font(AppFonts.heading(16))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.md)
            .padding(.horizontal, AppSpacing.lg)
            .background(background)
            .foregroundColor(foreground)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1.5))
            .cornerRadius(14)
        }
        .buttonStyle(.plain)
    }

    private var background: Color {
        switch style {
        case .filled:   return AppColors.primary
        case .outlined: return Color.clear
        case .ghost:    return Color.clear
        }
    }
    private var foreground: Color {
        switch style {
        case .filled:   return .white
        case .outlined: return AppColors.primary
        case .ghost:    return AppColors.textSecondary
        }
    }
    private var border: Color {
        switch style {
        case .filled:   return Color.clear
        case .outlined: return AppColors.primary
        case .ghost:    return Color.clear
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        PrimaryButton(title: "Start Run", icon: "play.fill") {}
        PrimaryButton(title: "Settings", icon: "gear", style: .outlined) {}
        PrimaryButton(title: "Cancel", style: .ghost) {}
    }
    .padding()
    .background(AppColors.background)
}
