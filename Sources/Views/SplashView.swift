import SwiftUI

/// S0 スプラッシュ (画面設計 §S0)。
/// 架空企業「GENERICORP サポートセンター」のロゴを中央に出し、約 1.5 秒後に onFinish()。
/// 演出はあくまで事務的・無機質に。静かにフェードインするだけ。
struct SplashView: View {

    /// 表示完了の通知。RootView 側で router.finishSplash() を呼ぶ。
    private let onFinish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    init(onFinish: @escaping () -> Void) {
        self.onFinish = onFinish
    }

    var body: some View {
        ZStack {
            Theme.Color.bg
                .ignoresSafeArea()

            VStack(spacing: Theme.Spacing.md) {
                // コーポレートマーク代わりの無機質な記号(SF Symbols)。
                Image(systemName: "building.columns")
                    .font(.system(size: Theme.Layout.iconMD, weight: .regular))
                    .foregroundStyle(Theme.Color.brand)
                    .accessibilityHidden(true)

                Text("GENERICORP")
                    .font(Theme.Font.body(26, weight: .bold))
                    .foregroundStyle(Theme.Color.brand)
                    .tracking(2)

                Text("サポートセンター")
                    .font(Theme.Font.sub(15, weight: .medium))
                    .foregroundStyle(Theme.Color.inkSub)
                    .tracking(1)

                Divider()
                    .frame(width: 120)
                    .padding(.top, Theme.Spacing.sm)

                Text("ただ今、担当者におつなぎしております。")
                    .font(Theme.Font.sub(12))
                    .foregroundStyle(Theme.Color.inkSub)
                    .multilineTextAlignment(.center)
                    .padding(.top, Theme.Spacing.xs)
            }
            .padding(.horizontal, Theme.Spacing.xl)
            .multilineTextAlignment(.center)
            .opacity(appeared ? 1 : 0)
            .animation(
                reduceMotion ? .easeInOut(duration: 0.01) : .easeIn(duration: 0.6),
                value: appeared
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel("GENERICORP サポートセンター。ただ今、担当者におつなぎしております。")
        }
        .task {
            appeared = true
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            // 早期に画面が破棄され .task がキャンセルされた場合は遷移しない。
            guard !Task.isCancelled else { return }
            onFinish()
        }
    }
}
