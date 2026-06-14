import SwiftUI

/// S5 敗北画面 (画面設計 §S5)。
///
/// 「お客様との回線が切断されました」風の無機質表示。敗北はゲームらしく責めず、
/// 慇懃無礼な企業サポートに事務的に突き放される=理不尽さで笑わせるトーンを貫く。
/// - `.heartEmpty`: FAQ送り(「FAQをご確認のうえ…」)
/// - `.turnLimit` / nil: 電話回し(「担当の者よりお電話を…」)
struct LoseView: View {

    private let summary: GameSummary
    @ObservedObject private var router: AppRouter

    init(summary: GameSummary, router: AppRouter) {
        self.summary = summary
        self.router = router
    }

    // 締めの出し分け。defeatReason により突き放し方を変える。
    private var brushOffTitle: String {
        switch summary.defeatReason {
        case .heartEmpty:
            return "本件はFAQにて承ります"
        case .turnLimit, .none:
            return "担当の者よりお電話いたします"
        }
    }

    private var brushOffDetail: String {
        switch summary.defeatReason {
        case .heartEmpty:
            return "恐れ入りますが、本件は「よくあるご質問」をご確認のうえ、改めてお問い合わせください。なお、該当の項目は現在準備中でございます。"
        case .turnLimit, .none:
            return "ただ今、担当部署へ確認しております。折り返し担当の者よりお電話を差し上げますので、今しばらくお待ちください。お電話の時期は未定でございます。"
        }
    }

    // 回線切断の事由表記(無機質)。
    private var reasonCode: String {
        switch summary.defeatReason {
        case .heartEmpty:  return "事由: 受付終了 (FAQ-EMPTY)"
        case .turnLimit:   return "事由: 受付時間超過 (CALL-BACK)"
        case .none:        return "事由: 受付終了"
        }
    }

    var body: some View {
        ZStack {
            Theme.Color.bg.ignoresSafeArea()

            VStack(spacing: Theme.Spacing.xl) {
                Spacer(minLength: Theme.Spacing.lg)

                disconnectionCard

                resultBlock

                Spacer(minLength: Theme.Spacing.lg)

                actions
            }
            .frame(maxWidth: Theme.Layout.contentMaxWidth)
            .padding(.horizontal, Theme.Spacing.screenH)
            .padding(.vertical, Theme.Spacing.xl)
        }
    }

    // MARK: - 回線切断カード

    private var disconnectionCard: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "phone.down.fill")
                .font(.system(size: Theme.Layout.iconSM, weight: .regular))
                .foregroundStyle(Theme.Color.inkSub)
                .accessibilityHidden(true)

            VStack(spacing: Theme.Spacing.sm) {
                Text("お客様との回線が切断されました")
                    .font(Theme.Font.body(18, weight: .semibold))
                    .foregroundStyle(Theme.Color.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(reasonCode)
                    .font(Theme.Font.sub(12, weight: .regular))
                    .foregroundStyle(Theme.Color.inkSub)
                    .multilineTextAlignment(.center)
            }

            Rectangle()
                .fill(Theme.Color.line)
                .frame(height: 1)

            VStack(spacing: Theme.Spacing.sm) {
                Text(brushOffTitle)
                    .font(Theme.Font.body(16, weight: .semibold))
                    .foregroundStyle(Theme.Color.brand)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(brushOffDetail)
                    .font(Theme.Font.body(15))
                    .foregroundStyle(Theme.Color.inkSub)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(Theme.Color.surface)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .shadow(color: Theme.Shadow.color, radius: Theme.Shadow.radius, y: Theme.Shadow.y)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("お客様との回線が切断されました。\(brushOffTitle)。\(brushOffDetail)")
    }

    // MARK: - 結果(何ターン粘ったか)

    private var resultBlock: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("対応記録")
                .font(Theme.Font.sub(12, weight: .semibold))
                .foregroundStyle(Theme.Color.inkSub)
                .accessibilityHidden(true)

            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                Text("\(summary.turns)")
                    .font(Theme.Font.numeric(34, weight: .bold))
                    .foregroundStyle(Theme.Color.ink)
                Text("ターン")
                    .font(Theme.Font.body(15))
                    .foregroundStyle(Theme.Color.inkSub)
            }

            Text("食い下がっていただきましたが、謝罪には至りませんでした。")
                .font(Theme.Font.sub(13))
                .foregroundStyle(Theme.Color.inkSub)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("対応記録。\(summary.turns)ターン食い下がっていただきましたが、謝罪には至りませんでした。")
    }

    // MARK: - アクション

    private var actions: some View {
        VStack(spacing: Theme.Spacing.md) {
            PrimaryButton(
                title: "もう一度お問い合わせる",
                style: .brand,
                systemImage: "arrow.clockwise"
            ) {
                router.nextTopic()
            }
            .accessibilityHint("別のご用件で、もう一度はじめます")

            PrimaryButton(
                title: "受付に戻る",
                style: .ghost,
                systemImage: "house"
            ) {
                router.goHome()
            }
            .accessibilityHint("ホーム画面に戻ります")
        }
    }
}
