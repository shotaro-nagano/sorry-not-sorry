import SwiftUI

/// サジェスト返答トレイ (画面設計 §S3)。3〜4 件をタップで送信。
/// 重要: 噛み合い情報(対応フェーズ・効果量・急所か)は UI に一切露出しない。
/// プレイヤーが文面から「正しい手」を見抜く必要がある = 攻略性 (要件 §3.2.1)。
struct SuggestionChipRow: View {
    let suggestions: [Suggestion]
    let isEnabled: Bool
    let onSelect: (Suggestion) -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(suggestions) { suggestion in
                Button {
                    onSelect(suggestion)
                } label: {
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(systemName: suggestion.category.symbolName)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.Color.inkSub)
                            .frame(width: 18)
                        Text(suggestion.text)
                            .font(Theme.Font.body(15))
                            .foregroundStyle(Theme.Color.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.sm + 2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
                            .fill(Theme.Color.surface)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.chip, style: .continuous)
                            .stroke(Theme.Color.line, lineWidth: 1)
                    )
                }
                .buttonStyle(PressableButtonStyle())
                .disabled(!isEnabled)
                .opacity(isEnabled ? 1 : 0.5)
                .accessibilityLabel(suggestion.text)
                .accessibilityHint("この返答を送信")
            }
        }
    }
}
