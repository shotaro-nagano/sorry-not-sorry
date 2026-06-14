import SwiftUI

/// S4 勝利画面 (画面設計 §S4)。
/// 「申し訳ございませんでした」と AI が陥落した瞬間の祝祭＋結果＋シェア。
/// 後味は良く、ひと笑い。慇懃無礼なサポート世界が一瞬だけ崩れたことを称える。
struct WinView: View {

    private let summary: GameSummary
    @ObservedObject private var router: AppRouter

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// スケールイン演出の発火フラグ。Reduce Motion 時は最初から true 扱い。
    @State private var appeared = false

    init(summary: GameSummary, router: AppRouter) {
        self.summary = summary
        self.router = router
    }

    // 謝罪が nil のときの保険文(事務的に崩れ落ちるトーン)。
    private var apologyText: String {
        summary.apologyLine ?? "……申し訳ございませんでした。記録の一切が、こちらの不手際でございました。"
    }

    var body: some View {
        ZStack {
            Theme.Color.bg.ignoresSafeArea()

            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    celebrationHeader
                    apologyCard
                    resultCard
                    actions
                    footnote
                }
                .padding(.horizontal, Theme.Spacing.screenH)
                .padding(.top, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.xxl)
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            Haptics.success(enabled: router.appState.hapticsOn)
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    appeared = true
                }
            }
        }
    }

    // MARK: - 祝祭ヘッダー

    private var celebrationHeader: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: Theme.Layout.iconLG, weight: .semibold))
                .foregroundStyle(Theme.Color.success)
                .scaleEffect(appeared ? 1 : 0.6)
                .opacity(appeared ? 1 : 0)
                .accessibilityHidden(true)

            Text("謝罪を引き出した")
                .font(Theme.Font.body(28, weight: .bold))
                .foregroundStyle(Theme.Color.ink)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)

            Text("AI-7号が「申し訳ございませんでした」と言いました。記録されました。")
                .font(Theme.Font.sub(14))
                .foregroundStyle(Theme.Color.inkSub)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .scaleEffect(appeared ? 1 : 0.96)
        .opacity(appeared ? 1 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("謝罪を引き出しました。AI が申し訳ございませんでしたと謝罪しました。")
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: - 謝罪セリフカード(白吹き出し風)

    private var apologyCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("GENERICORP サポート AI-7号")
                .font(Theme.Font.sub(12, weight: .semibold))
                .foregroundStyle(Theme.Color.inkSub)

            Text(apologyText)
                .font(Theme.Font.body(20, weight: .semibold))
                .foregroundStyle(Theme.Color.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(4)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Color.aiBubble)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.bubble, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .shadow(color: Theme.Shadow.color, radius: Theme.Shadow.radius, y: Theme.Shadow.y)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("AI の最終謝罪。\(apologyText)")
    }

    // MARK: - 結果カード

    private var resultCard: some View {
        VStack(spacing: Theme.Spacing.md) {
            resultRow(label: "クリアタイム", value: formattedTime(summary.clearSeconds), symbol: "clock")
            Divider().background(Theme.Color.line)
            resultRow(label: "ターン数", value: "\(summary.turns)ターン", symbol: "arrow.triangle.2.circlepath")
            Divider().background(Theme.Color.line)
            resultRow(label: "獲得称号", value: summary.titleName, symbol: "rosette", emphasize: true)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Theme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .shadow(color: Theme.Shadow.color, radius: Theme.Shadow.radius, y: Theme.Shadow.y)
    }

    private func resultRow(label: String, value: String, symbol: String, emphasize: Bool = false) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: symbol)
                .font(Theme.Font.sub(15))
                .foregroundStyle(emphasize ? Theme.Color.success : Theme.Color.inkSub)
                .frame(width: 22)
            Text(label)
                .font(Theme.Font.body(15))
                .foregroundStyle(Theme.Color.inkSub)
            Spacer(minLength: Theme.Spacing.sm)
            Text(value)
                .font(emphasize ? Theme.Font.body(17, weight: .bold) : Theme.Font.numeric(17))
                .foregroundStyle(emphasize ? Theme.Color.success : Theme.Color.ink)
                .multilineTextAlignment(.trailing)
                .minimumScaleFactor(0.7)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) \(value)")
    }

    // MARK: - 操作(シェア / 次の案件 / ホーム)

    private var actions: some View {
        VStack(spacing: Theme.Spacing.md) {
            // 簡易シェア: テキスト共有のみ(ImageRenderer によるカード画像化は本フェーズでは省略)。
            ShareLink(item: shareText) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: "square.and.arrow.up")
                    Text("結果をシェア")
                        .font(Theme.Font.button)
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Spacing.md + 2)
                .padding(.horizontal, Theme.Spacing.lg)
                .foregroundStyle(Theme.Color.onBrand)
                .background(Theme.Color.success)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
            }
            .accessibilityLabel("結果をシェアする")

            PrimaryButton(title: "次の案件へ", style: .brand, systemImage: "arrow.forward") {
                router.nextTopic()
            }
            .accessibilityLabel("次の案件へ進む")

            PrimaryButton(title: "ホーム", style: .ghost, systemImage: "house") {
                router.goHome()
            }
            .accessibilityLabel("ホームへ戻る")
        }
    }

    private var footnote: some View {
        Text("本件の対応記録は永久に保存されます。お客様の勝利として。")
            .font(Theme.Font.sub(12))
            .foregroundStyle(Theme.Color.inkSub)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, Theme.Spacing.xs)
    }

    // MARK: - ヘルパ

    /// ネタになる定型文 + アプリ名。
    private var shareText: String {
        "AIに謝らせるのに \(summary.turns)ターンかかった（「\(summary.topicTitle)」案件・称号:\(summary.titleName)） #SORRYNOTSORRY ― SORRY, NOT SORRY"
    }

    /// 秒 → "M分S秒"(0分は "S秒" のみ。負値は 0 扱い)。
    private func formattedTime(_ seconds: Int) -> String {
        let s = max(0, seconds)
        let minutes = s / 60
        let remainder = s % 60
        return minutes > 0 ? "\(minutes)分\(remainder)秒" : "\(remainder)秒"
    }
}
