import SwiftUI

/// S3 本体チャット画面。
/// 「まじめに不気味な企業サポート」窓口で、AI-7号に謝罪させるコアループの舞台。
/// spine の API には一切手を入れず、与えられた型・トークン・部品だけで構成する。
///
/// 契約 (ARCHITECTURE.md §3): `ChatView(viewModel: GameViewModel, router: AppRouter)`。
/// router/appState は @EnvironmentObject を使わず init で受け取り @ObservedObject で保持する。
struct ChatView: View {

    @ObservedObject private var viewModel: GameViewModel
    @ObservedObject private var router: AppRouter

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(viewModel: GameViewModel, router: AppRouter) {
        self.viewModel = viewModel
        self.router = router
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            messageList
            footer
        }
        .background(Theme.Color.bg.ignoresSafeArea())
        // 手応えハプティクス。可否は router 経由の appState を参照する(ChatView は appState を持たない)。
        .onChange(of: viewModel.lastEngagement) { _ in
            if let engagement = viewModel.lastEngagement {
                Haptics.play(for: engagement, enabled: router.appState.hapticsOn)
            }
        }
    }

    // MARK: - 上部ヘッダー (コーポレート紺の帯。謝罪ゲージを常時表示)
    private var header: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(alignment: .center, spacing: Theme.Spacing.sm) {
                Button {
                    router.goHome()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(Theme.Font.body(18, weight: .semibold))
                        .foregroundStyle(Theme.Color.onBrand)
                        .frame(width: 32, height: 32, alignment: .leading)
                }
                .accessibilityLabel("お問い合わせを終了して戻る")

                VStack(alignment: .leading, spacing: 1) {
                    Text("GENERICORP サポート")
                        .font(Theme.Font.body(16, weight: .semibold))
                        .foregroundStyle(Theme.Color.onBrand)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("サポート担当 AI-7号")
                        .font(Theme.Font.sub(12))
                        .foregroundStyle(Theme.Color.onBrand.opacity(0.8))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("GENERICORP サポート、サポート担当 AI-7号")

                Spacer(minLength: Theme.Spacing.sm)
            }

            GaugeBar(
                title: "謝罪まで",
                progress: viewModel.sorryProgress,
                tint: Theme.Color.gaugeSorry,
                onDark: true
            )
        }
        .padding(.horizontal, Theme.Spacing.screenH)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.Color.brand)
    }

    // MARK: - 中央 (メッセージリスト + 自動スクロール + 入力中演出)
    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ForEach(viewModel.messages) { message in
                        ChatBubble(message: message)
                            .id(message.id)
                    }

                    if viewModel.isAITyping {
                        TypingIndicator()
                            .id(Self.typingAnchorID)
                    }

                    // 自動スクロールの着地点(常に最下部に置く透明アンカー)。
                    Color.clear
                        .frame(height: 1)
                        .id(Self.bottomAnchorID)
                }
                .padding(.horizontal, Theme.Spacing.screenH)
                .padding(.vertical, Theme.Spacing.md)
            }
            .onChange(of: viewModel.messages.count) { _ in
                scrollToBottom(proxy)
            }
            .onChange(of: viewModel.isAITyping) { _ in
                scrollToBottom(proxy)
            }
            .onAppear {
                scrollToBottom(proxy, animated: false)
            }
        }
    }

    // MARK: - 下部固定エリア (心臓ゲージ / サジェスト / 強気カード)
    private var footer: some View {
        VStack(spacing: Theme.Spacing.md) {
            GaugeBar(
                title: "心臓",
                progress: viewModel.heartProgress,
                tint: Theme.Color.gaugeTemper,
                showsPercent: false
            )

            // 小型端末/特大 Dynamic Type ではサジェストが画面外へ押し出されないよう、
            // 収まるときは自然配置、収まらないときだけ内部スクロールにする。
            ViewThatFits(in: .vertical) {
                suggestionTray
                ScrollView { suggestionTray }
                    .frame(maxHeight: Theme.Layout.suggestionTrayMaxHeight)
            }

            freeInputCard
        }
        .padding(.horizontal, Theme.Spacing.screenH)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(
            Theme.Color.surface
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Theme.Color.line)
                .frame(height: 1)
        }
    }

    private var suggestionTray: some View {
        SuggestionChipRow(
            suggestions: viewModel.suggestions,
            isEnabled: !viewModel.isAITyping && !viewModel.isFinished,
            onSelect: { suggestion in
                Task { await viewModel.select(suggestion) }
            }
        )
    }

    // 強気カード(L3 自由入力)。本コアループ版では表示のみで常に無効。
    private var freeInputCard: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(
                title: "強気カード(残\(viewModel.freeInputCharges)) 自由入力",
                style: .ghost,
                systemImage: "pencil.line"
            ) {
                // 無効化されているため発火しない。
            }
            .disabled(true)
            .opacity(0.5)
            .accessibilityLabel("強気カード、残り\(viewModel.freeInputCharges)回、自由入力")
            .accessibilityHint("AI連携はフェーズ3。本版では未実装です")

            Text("AI連携はフェーズ3（本版は未実装）")
                .font(Theme.Font.sub(11))
                .foregroundStyle(Theme.Color.inkSub)
                .frame(maxWidth: .infinity, alignment: .center)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - 内部ヘルパ
    private func scrollToBottom(_ proxy: ScrollViewProxy, animated: Bool = true) {
        let anchor = viewModel.isAITyping ? Self.typingAnchorID : Self.bottomAnchorID
        // Reduce Motion 時は自動スクロールをアニメーションさせず即時移動する(04 2.4)。
        if animated && !reduceMotion {
            withAnimation(.easeOut(duration: 0.25)) {
                proxy.scrollTo(anchor, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(anchor, anchor: .bottom)
        }
    }

    private static let bottomAnchorID = "chat.bottom.anchor"
    private static let typingAnchorID = "chat.typing.anchor"
}
