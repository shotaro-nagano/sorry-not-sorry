import SwiftUI

/// 「AI-7号が入力中…」の待ち演出 (画面設計 §S3 / §5)。
/// API 遅延の体感緩和を兼ねる。Reduce Motion 時は静的なドットに。
struct TypingIndicator: View {
    var agentName: String = "AI-7号"
    @State private var phase = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let timer = Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(Theme.Color.inkSub)
                        .frame(width: 6, height: 6)
                        .opacity(reduceMotion ? 0.6 : (phase == i ? 1.0 : 0.3))
                }
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous)
                    .fill(Theme.Color.aiBubble)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous)
                    .stroke(Theme.Color.line, lineWidth: 1)
            )

            Text("\(agentName)が入力中…")
                .font(Theme.Font.sub(12))
                .foregroundStyle(Theme.Color.inkSub)
            Spacer(minLength: 0)
        }
        .onReceive(timer) { _ in
            guard !reduceMotion else { return }
            phase = (phase + 1) % 3
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(agentName)が入力中")
    }
}
