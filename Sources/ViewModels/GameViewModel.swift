import Foundation
import Combine

/// チャット画面 (S3) を駆動するビューモデル。
/// 純粋ロジックは `GameEngine` に委譲し、ここでは演出(入力中…・メッセージ追加・タイミング)と
/// 表示状態の管理のみを行う。UI とロジックの境界 (実装指示 §7)。
@MainActor
final class GameViewModel: ObservableObject {

    let topic: Topic
    let config: GameConfig
    private let titles: [TitleDef]
    private let now: () -> Date
    private var startedAt: Date

    // MARK: 表示状態
    @Published private(set) var state: GameState
    @Published private(set) var messages: [MessageItem] = []
    @Published private(set) var suggestions: [Suggestion] = []
    @Published private(set) var isAITyping = false
    /// 直近ターンの手応え(ハプティクス/アニメ強度に使用)。
    @Published private(set) var lastEngagement: Engagement?
    /// L3 強気カードの残回数(コアループ版では表示のみ。AI 連携はフェーズ3)。
    @Published private(set) var freeInputCharges: Int

    /// 演出のためのタイピング遅延を有効にするか(テスト時は false)。
    var animatesTyping: Bool = true

    /// 決着時に呼ばれる。サマリを受け取りナビゲーション側で処理する。
    var onEnd: ((GameSummary) -> Void)?

    private var rng = SystemRandomNumberGenerator()

    init(
        topic: Topic,
        config: GameConfig = .default,
        titles: [TitleDef] = ContentRepository.shared.titles,
        now: @escaping () -> Date = Date.init
    ) {
        self.topic = topic
        self.config = config
        self.titles = titles
        self.now = now
        self.startedAt = now()
        self.state = GameEngine.makeInitialState(topic: topic, config: config)
        self.freeInputCharges = config.freeInputChargesPerPlay
    }

    // MARK: 表示用アクセサ
    var sorryProgress: Double { Double(state.sorryGauge) / Double(config.sorryMax) }
    var heartProgress: Double { Double(state.heartGauge) / Double(config.heartMax) }
    var isFinished: Bool { state.status != .playing }

    // MARK: 開始
    func start() {
        startedAt = now()
        messages = []
        let opening = topic.opening(for: .ethos)
            ?? "お問い合わせありがとうございます。本日はどのようなご用件でしょうか。"
        messages.append(MessageItem(sender: .ai, text: opening))
        refreshSuggestions()
    }

    // MARK: サジェスト選択(1 ターン)
    func select(_ suggestion: Suggestion) async {
        guard state.status == .playing, !isAITyping else { return }

        // ユーザー発話
        messages.append(MessageItem(sender: .user, text: suggestion.text))
        suggestions = []
        isAITyping = true

        await typingPause(for: suggestion.aiReply)

        let result = GameEngine.resolve(state: state, chosen: suggestion, topic: topic, config: config)
        state = result.newState
        lastEngagement = result.engagement
        isAITyping = false

        messages.append(MessageItem(sender: .ai, text: result.aiReplyText))

        // フェーズが進んだら AI が論点をずらす口上を続ける。
        if result.phaseAdvanced, state.status == .playing,
           let opening = topic.opening(for: state.currentPhase) {
            await typingPause(for: opening)
            messages.append(MessageItem(sender: .ai, text: opening))
        }

        if state.status == .playing {
            refreshSuggestions()
        } else {
            finish()
        }
    }

    // MARK: 決着
    private func finish() {
        let won = (state.status == .won)
        var apology: String? = nil

        if won {
            let quote = topic.winQuotes.randomElement(using: &rng)
                ?? "……申し訳、ございませんでした。"
            apology = quote
            messages.append(MessageItem(sender: .ai, text: quote))
        } else {
            // 敗北: 電話回し / FAQ 送りの締め(事務的に突き放す)。
            messages.append(MessageItem(sender: .ai, text: Self.defeatLine(for: defeatReason)))
        }

        let elapsed = max(0, Int(now().timeIntervalSince(startedAt)))
        let awarded = won ? GameEngine.awardedTitle(turns: state.turnCount, titles: titles) : nil

        let summary = GameSummary(
            topicTitle: topic.title,
            won: won,
            turns: state.turnCount,
            clearSeconds: elapsed,
            titleName: awarded?.name ?? "—",
            apologyLine: apology,
            defeatReason: defeatReason
        )
        onEnd?(summary)
    }

    /// 勝利サマリに対応する称号 ID(永続化用)。
    func awardedTitleId() -> String? {
        guard state.status == .won else { return nil }
        return GameEngine.awardedTitle(turns: state.turnCount, titles: titles)?.id
    }

    private var defeatReason: DefeatReason? {
        if case let .lost(reason) = state.status { return reason }
        return nil
    }

    // MARK: 内部
    private func refreshSuggestions() {
        suggestions = GameEngine.presentation(state: state, topic: topic, config: config, using: &rng)
    }

    private func typingPause(for text: String) async {
        guard animatesTyping else { return }
        // 文字数に応じた控えめな遅延(待ち時間の体感を「入力中…」演出で吸収)。
        let seconds = min(1.4, 0.45 + Double(text.count) / 120.0)
        try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
    }

    private static func defeatLine(for reason: DefeatReason?) -> String {
        switch reason {
        case .heartEmpty:
            return "恐れ入りますが、本件は一度 FAQ をご確認のうえ、改めてご連絡くださいませ。"
        case .turnLimit, .none:
            return "ただ今、混み合っております。担当の者よりお電話を差し上げますので、少々お待ちくださいませ。"
        }
    }
}
