import SwiftUI

/// S2 ご用件提示画面。
/// お題(Topic)を「お問い合わせ受付票」として 1 枚のカードに提示し、
/// プレイヤーをチャット(交渉)へ送り出す。
/// 世界観: まじめに不気味な企業サポート。慇懃無礼・事務的・絶対に謝らない。
struct TopicView: View {

    let topic: Topic
    let isDaily: Bool
    @ObservedObject private var router: AppRouter

    init(topic: Topic, isDaily: Bool, router: AppRouter) {
        self.topic = topic
        self.isDaily = isDaily
        self.router = router
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Theme.Color.bg.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    if isDaily {
                        dailyBadge
                    }

                    receiptCard

                    callToAction
                }
                .padding(.horizontal, Theme.Spacing.screenH)
                .padding(.top, Theme.Spacing.xxl + Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.xxl)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            backButton
                .padding(.horizontal, Theme.Spacing.screenH)
                .padding(.top, Theme.Spacing.sm)
        }
    }

    // MARK: - 戻る

    private var backButton: some View {
        Button(action: { router.goHome() }) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "chevron.backward")
                Text("受付に戻る")
                    .font(Theme.Font.button)
            }
            .foregroundStyle(Theme.Color.brand)
            .padding(.vertical, Theme.Spacing.sm)
            .padding(.trailing, Theme.Spacing.sm)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("受付に戻る")
        .accessibilityHint("ホーム画面に戻ります")
    }

    // MARK: - 本日の特別案件ラベル

    private var dailyBadge: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(Theme.Font.sub(12, weight: .semibold))
            Text("本日の特別案件")
                .font(Theme.Font.sub(13, weight: .semibold))
                .minimumScaleFactor(0.8)
        }
        .foregroundStyle(Theme.Color.onBrand)
        .padding(.vertical, Theme.Spacing.xs + 2)
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.Color.brand)
        .clipShape(Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("本日の特別案件")
    }

    // MARK: - 受付票カード

    private var receiptCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {

            // 受付票の事務的なヘッダ行
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "tray.full")
                    .font(Theme.Font.sub(13, weight: .semibold))
                Text("お問い合わせ受付票")
                    .font(Theme.Font.sub(12, weight: .semibold))
                    .tracking(0.5)
                Spacer(minLength: Theme.Spacing.sm)
                Text("受付番号 " + receiptNumber)
                    .font(Theme.Font.numeric(12, weight: .medium))
                    .foregroundStyle(Theme.Color.inkSub)
            }
            .foregroundStyle(Theme.Color.inkSub)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("お問い合わせ受付票 受付番号 " + receiptNumber)

            Divider().background(Theme.Color.line)

            // 件名(見出し)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("件名")
                    .font(Theme.Font.sub(12, weight: .semibold))
                    .foregroundStyle(Theme.Color.inkSub)
                Text(topic.title)
                    .font(Theme.Font.title)
                    .foregroundStyle(Theme.Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("件名、" + topic.title)

            // ご用件(状況文)
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("ご用件")
                    .font(Theme.Font.sub(12, weight: .semibold))
                    .foregroundStyle(Theme.Color.inkSub)
                Text(topic.situation)
                    .font(Theme.Font.body(16))
                    .foregroundStyle(Theme.Color.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("ご用件、" + topic.situation)

            // お手元の証跡
            if !topic.evidence.isEmpty {
                evidenceSection
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Theme.Spacing.xl)
        .background(Theme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(Theme.Color.line, lineWidth: 1)
        )
        .shadow(color: Theme.Shadow.color, radius: Theme.Shadow.radius, x: 0, y: Theme.Shadow.y)
    }

    // MARK: - 証跡(箇条書き)

    private var evidenceSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(Theme.Font.sub(12, weight: .semibold))
                Text("お手元の証跡")
                    .font(Theme.Font.sub(12, weight: .semibold))
            }
            .foregroundStyle(Theme.Color.inkSub)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(Array(topic.evidence.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                        Image(systemName: "doc")
                            .font(Theme.Font.sub(13))
                            .foregroundStyle(Theme.Color.inkSub)
                            .accessibilityHidden(true)
                        Text(item)
                            .font(Theme.Font.body(15))
                            .foregroundStyle(Theme.Color.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("証跡、" + item)
                }
            }
            .padding(Theme.Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.Color.bg)
            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.button, style: .continuous))
        }
    }

    // MARK: - CTA(この理不尽を許しません?)

    private var callToAction: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("この理不尽、許しますか?")
                .font(Theme.Font.body(18, weight: .semibold))
                .foregroundStyle(Theme.Color.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text("当窓口までお問い合わせください。担当者が誠心誠意、論点をずらしてご対応いたします。")
                .font(Theme.Font.sub(13))
                .foregroundStyle(Theme.Color.inkSub)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            PrimaryButton(
                title: "お問い合わせる",
                style: .brand,
                systemImage: "bubble.left.and.bubble.right"
            ) {
                router.beginChat(topic, isDaily: isDaily)
            }
            .padding(.top, Theme.Spacing.xs)
            .accessibilityLabel("お問い合わせる")
            .accessibilityHint("サポート担当との交渉を開始します")
        }
    }

    // MARK: - 受付番号(お題 ID から決定的に生成。架空の事務的体裁)

    private var receiptNumber: String {
        var hash: UInt32 = 5381
        for byte in topic.id.utf8 {
            hash = (hash &* 33) &+ UInt32(byte)
        }
        let number = hash % 1_000_000
        return String(format: "No.%06u", number)
    }
}
