import SwiftUI

/// S1: ホーム = GENERICORP サポートの「問い合わせ窓口」トップ。
/// 事務的で無機質なコールセンターの受付画面を装う。ゲーム臭は出さない。
struct HomeView: View {
    @ObservedObject private var router: AppRouter
    @ObservedObject private var appState: AppState

    init(router: AppRouter, appState: AppState) {
        self.router = router
        self.appState = appState
    }

    var body: some View {
        ZStack(alignment: .top) {
            Theme.Color.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        inquirySection
                        dailySection
                        titleSection
                        collectionSection
                    }
                    .padding(.horizontal, Theme.Spacing.screenH)
                    .padding(.top, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.xxl)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    // MARK: - ヘッダー帯

    private var header: some View {
        ZStack {
            Text("GENERICORP サポート")
                .font(Theme.Font.title)
                .foregroundStyle(Theme.Color.onBrand)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)

            HStack {
                Spacer()
                Button(action: { router.showSettings() }) {
                    Image(systemName: "gearshape")
                        .font(Theme.Font.body(20, weight: .semibold))
                        .foregroundStyle(Theme.Color.onBrand)
                        .padding(Theme.Spacing.xs)
                }
                .accessibilityLabel("設定")
            }
        }
        .padding(.horizontal, Theme.Spacing.screenH)
        .padding(.vertical, Theme.Spacing.md)
        .frame(maxWidth: .infinity)
        .background(Theme.Color.brand.ignoresSafeArea(edges: .top))
    }

    // MARK: - 主CTA(問い合わせ窓口)

    private var inquirySection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionLabel("お客様窓口")
            Text("ご不明点・ご不満は当窓口にて承っております。担当 AI が誠心誠意、対応いたします。")
                .font(Theme.Font.body(15))
                .foregroundStyle(Theme.Color.inkSub)
                .fixedSize(horizontal: false, vertical: true)

            PrimaryButton(
                title: "お問い合わせを始める",
                style: .brand,
                systemImage: "headphones",
                action: { router.startRandom() }
            )
            .accessibilityHint("無作為に選ばれた案件で担当 AI への問い合わせを開始します")
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    // MARK: - 本日の特別案件(デイリー)

    private var dailySection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                sectionLabel("本日の特別案件")
                Spacer()
                dailyStatusBadge
            }

            PrimaryButton(
                title: "デイリーお題",
                style: .ghost,
                systemImage: "calendar",
                action: { router.startDaily() }
            )
            .accessibilityHint(appState.isDailyCleared()
                               ? "本日分は対応済みです。再度取り組むこともできます"
                               : "本日割り当てられた案件に対応します")
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
    }

    @ViewBuilder private var dailyStatusBadge: some View {
        if appState.isDailyCleared() {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "checkmark.seal.fill")
                Text("本日達成済み")
                    .font(Theme.Font.sub(13, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.success)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("本日のデイリー案件は達成済み")
        } else {
            HStack(spacing: Theme.Spacing.xs) {
                Circle()
                    .fill(Theme.Color.gaugeTemper)
                    .frame(width: 8, height: 8)
                Text("未対応")
                    .font(Theme.Font.sub(13, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.gaugeTemper)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("本日のデイリー案件は未対応")
        }
    }

    // MARK: - 獲得称号

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            sectionLabel("獲得称号")
            Text(highestUnlockedTitleName)
                .font(Theme.Font.body(18, weight: .semibold))
                .foregroundStyle(Theme.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Theme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("獲得称号: \(highestUnlockedTitleName)")
    }

    /// 達成済みのうち最上位(= maxTurns が最小。nil の無条件称号は最下位扱い)の称号名。無ければ "なし"。
    private var highestUnlockedTitleName: String {
        let unlocked = router.content.titles.filter { appState.unlockedTitleIds.contains($0.id) }
        let best = unlocked.min { lhs, rhs in
            (lhs.maxTurns ?? Int.max) < (rhs.maxTurns ?? Int.max)
        }
        return best?.name ?? "なし"
    }

    // MARK: - コレクション導線

    private var collectionSection: some View {
        PrimaryButton(
            title: "コレクションを見る",
            style: .ghost,
            systemImage: "square.grid.2x2",
            action: { router.showCollection() }
        )
        .accessibilityHint("獲得した称号と集めた謝罪記録を確認します")
    }

    // MARK: - 共通パーツ

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(Theme.Font.sub(13, weight: .semibold))
            .foregroundStyle(Theme.Color.inkSub)
            .textCase(.none)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
            .fill(Theme.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .stroke(Theme.Color.line, lineWidth: 1)
            )
            .shadow(color: Theme.Shadow.color, radius: Theme.Shadow.radius, y: Theme.Shadow.y)
    }
}
