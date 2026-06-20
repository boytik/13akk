import SwiftUI

enum ResourceIcon: String {
    case skill  = "icon_skill"
    case fame   = "icon_fame"
    case money  = "icon_money"
    case morale = "icon_morale"
}

struct ResourceBar: View {
    let label: String
    let value: Int
    let color: Color
    let icon: ResourceIcon

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                Image(icon.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 18, height: 18)
                Text(label.uppercased())
                    .font(AppFonts.caption(10))
                    .foregroundColor(AppColors.textSecondary)
                Spacer()
                Text("\(value)")
                    .font(AppFonts.mono(11))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.surfaceSunken)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor)
                        .frame(width: geo.size.width * CGFloat(value) / 100)
                        .animation(.spring(response: 0.4), value: value)
                }
            }
            .frame(height: 6)
        }
    }

    private var barColor: Color {
        if value <= 20 { return AppColors.danger }
        if value >= 80 { return color.opacity(0.7) }
        return color
    }
}

#Preview {
    VStack(spacing: 12) {
        ResourceBar(label: "Skill",  value: 75, color: AppColors.skillColor,  icon: .skill)
        ResourceBar(label: "Fame",   value: 20, color: AppColors.fameColor,   icon: .fame)
        ResourceBar(label: "Money",  value: 50, color: AppColors.moneyColor,  icon: .money)
        ResourceBar(label: "Morale", value: 90, color: AppColors.moraleColor, icon: .morale)
    }
    .padding()
    .background(AppColors.background)
}
