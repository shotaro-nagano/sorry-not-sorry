import SwiftUI

/// 2 本のゲージ(謝罪・心臓)に使う水平バー (画面設計 §S3)。
/// progress は 0.0...1.0。数値は Rounded フォントで強調。Reduce Motion 対応。
struct GaugeBar: View {
    let title: String
    let progress: Double
    let tint: Color
    /// 末尾に「謝罪まで48%」のような数値を出すか。
    var showsPercent: Bool = true
    /// ラベルを左に出すか(false ならバーのみ)。
    var showsTitle: Bool = true
    /// 暗背景(コーポレート紺ヘッダー等)に載せる場合 true。文字を明色にしてコントラストを確保。
    var onDark: Bool = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var clamped: Double { min(1, max(0, progress)) }
    private var percentText: String { "\(Int((clamped * 100).rounded()))%" }
    private var titleColor: Color { onDark ? Theme.Color.onBrand : Theme.Color.inkSub }
    private var percentColor: Color { onDark ? Theme.Color.onBrand : tint }
    private var trackColor: Color { onDark ? Theme.Color.onBrand.opacity(0.25) : Theme.Color.line }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if showsTitle || showsPercent {
                HStack {
                    if showsTitle {
                        Text(title)
                            .font(Theme.Font.sub(12, weight: .medium))
                            .foregroundStyle(titleColor)
                    }
                    Spacer(minLength: Theme.Spacing.xs)
                    if showsPercent {
                        Text(percentText)
                            .font(Theme.Font.numeric(13, weight: .semibold))
                            .foregroundStyle(percentColor)
                            .monospacedDigit()
                    }
                }
            }
            track
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(percentText)
    }

    private var track: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(trackColor)
                Capsule()
                    .fill(tint)
                    .frame(width: max(0, geo.size.width * clamped))
                    .animation(Theme.Motion.gauge(reduceMotion: reduceMotion), value: clamped)
            }
        }
        .frame(height: 8)
    }
}
