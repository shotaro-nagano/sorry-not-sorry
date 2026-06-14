import SwiftUI

/// 主要 CTA ボタン。事務的だが押しやすい。Dynamic Type で文字が折れても崩れない。
struct PrimaryButton: View {
    enum Style { case brand, accent, ghost }

    let title: String
    var style: Style = .brand
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .font(Theme.Font.button)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Theme.Spacing.md + 2)
            .padding(.horizontal, Theme.Spacing.lg)
            .foregroundStyle(foreground)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous)
                    .stroke(style == .ghost ? Theme.Color.line : .clear, lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var foreground: Color {
        switch style {
        case .brand:  return Theme.Color.onBrand
        case .accent: return Theme.Color.onBrand
        case .ghost:  return Theme.Color.brand
        }
    }

    @ViewBuilder private var background: some View {
        switch style {
        case .brand:  Theme.Color.brand
        case .accent: Theme.Color.success
        case .ghost:  Theme.Color.surface
        }
    }
}

/// 押下時に軽く沈むスタイル。
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
