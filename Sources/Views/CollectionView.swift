import SwiftUI

/// S6 コレクション (画面設計 §S6)。
/// 称号一覧 (未獲得はグレーアウト & 説明を伏せる) と「AIの断末魔コレクション」(集めた謝罪セリフ)。
/// 戻る → router.goHome()。
struct CollectionView: View {

    @ObservedObject private var appState: AppState
    @ObservedObject private var router: AppRouter
    private let titles: [TitleDef]

    init(appState: AppState, titles: [TitleDef], router: AppRouter) {
        self.appState = appState
        self.titles = titles
        self.router = router
    }

    var body: some View {
        ZStack {
            Theme.Color.bg
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        titlesSection
                        apologiesSection
                    }
                    .padding(.horizontal, Theme.Spacing.screenH)
                    .padding(.vertical, Theme.Spacing.lg)
                }
            }
        }
    }

    // MARK: ヘッダー
    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: { router.goHome() }) {
                Image(systemName: "chevron.left")
                    .font(Theme.Font.body(17, weight: .semibold))
                    .foregroundStyle(Theme.Color.onBrand)
                    .padding(Theme.Spacing.sm)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("戻る")

            Text("交渉記録")
                .font(Theme.Font.body(18, weight: .bold))
                .foregroundStyle(Theme.Color.onBrand)

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Color.brand)
    }

    // MARK: 称号
    private var titlesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionLabel("認定称号", systemImage: "rosette")

            VStack(spacing: Theme.Spacing.sm) {
                ForEach(titles) { title in
                    titleRow(title)
                }
            }
        }
    }

    private func titleRow(_ title: TitleDef) -> some View {
        let unlocked = appState.unlockedTitleIds.contains(title.id)
        return HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                .font(Theme.Font.body(18))
                .foregroundStyle(unlocked ? Theme.Color.brand : Theme.Color.inkSub)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text(unlocked ? title.name : "未認定")
                    .font(Theme.Font.body(16, weight: .semibold))
                    .foregroundStyle(unlocked ? Theme.Color.ink : Theme.Color.inkSub)
                    .fixedSize(horizontal: false, vertical: true)

                Text(unlocked ? title.descriptionText : "条件を満たすと記録されます。")
                    .font(Theme.Font.sub(13))
                    .foregroundStyle(Theme.Color.inkSub)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .opacity(unlocked ? 1 : 0.7)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            unlocked
                ? "認定済み。\(title.name)。\(title.descriptionText)"
                : "未認定の称号。条件を満たすと記録されます。"
        )
    }

    // MARK: 断末魔コレクション
    private var apologiesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            sectionLabel("AIの断末魔コレクション", systemImage: "quote.closing")

            if appState.collectedApologies.isEmpty {
                Text("まだありません")
                    .font(Theme.Font.body(15))
                    .foregroundStyle(Theme.Color.inkSub)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Theme.Spacing.lg)
                    .background(Theme.Color.surface)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                            .stroke(Theme.Color.line, lineWidth: 1)
                    )
                    .accessibilityLabel("断末魔の記録はまだありません。")
            } else {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(Array(appState.collectedApologies.enumerated()), id: \.offset) { _, line in
                        apologyRow(line)
                    }
                }
            }
        }
    }

    private func apologyRow(_ line: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.md) {
            Image(systemName: "quote.opening")
                .font(Theme.Font.sub(13))
                .foregroundStyle(Theme.Color.inkSub)
                .accessibilityHidden(true)

            Text(line)
                .font(Theme.Font.body(15))
                .foregroundStyle(Theme.Color.ink)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("断末魔の記録。\(line)")
    }

    // MARK: 共通
    private func sectionLabel(_ text: String, systemImage: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: systemImage)
                .font(Theme.Font.sub(13, weight: .semibold))
                .foregroundStyle(Theme.Color.inkSub)
                .accessibilityHidden(true)
            Text(text)
                .font(Theme.Font.body(15, weight: .bold))
                .foregroundStyle(Theme.Color.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityAddTraits(.isHeader)
    }
}
