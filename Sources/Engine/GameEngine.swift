import Foundation

/// ゲームのコアロジック。完全に純粋(副作用なし・UI 非依存・決定的)。
/// 要件 §3.2.1「噛み合い判定 / フェーズ進行 / 連投減衰」を実装する。
/// すべての調整値は `GameConfig` から受け取り、ここに数値リテラルを置かない。
enum GameEngine {

    // MARK: - 初期状態
    static func makeInitialState(topic: Topic, config: GameConfig) -> GameState {
        GameState(topicId: topic.id, maxTurns: config.maxTurns, startHeart: config.startHeart)
    }

    // MARK: - 1 ターンの解決
    /// プレイヤーが `chosen` を選んだ結果を計算して返す。`state` は変更せず新状態を返す。
    static func resolve(state: GameState, chosen: Suggestion, topic: Topic, config: GameConfig) -> TurnResult {
        var newState = state

        // すでに決着していれば何もしない(防御的)。
        guard state.status == .playing else {
            return TurnResult(newState: state, chosen: chosen, aiReplyText: chosen.aiReply,
                              sorryDelta: 0, heartDelta: 0, phaseAdvanced: false, engagement: .misaligned)
        }

        // --- 連投減衰係数 ---
        let factor = decayFactor(for: chosen, state: state, config: config)

        // --- 噛み合い度の素判定(減衰前) ---
        let baseClass = baseEngagement(for: chosen, currentPhase: state.currentPhase)

        // --- 連投で躱されたか(表示用ダウングレード) ---
        var engagement = baseClass
        if baseClass != .backfire && factor <= config.repeatedThreshold {
            engagement = .repeated
        }

        // --- 謝罪ゲージ増加(素クラスの量 × カード個性 × 減衰) ---
        let cardScale = Double(chosen.baseEffect) / 10.0
        var sorryGain = Int((Double(classSorry(baseClass, config: config)) * cardScale * factor).rounded())
        // 噛み合う手は減衰しても最低保証を割らない(同手連投でも詰まずに必ずクリア可能)。
        if baseClass == .aligned || baseClass == .weakpoint {
            sorryGain = max(sorryGain, config.alignedSorryFloor)
        }

        // --- 心臓ゲージ減少 / フェーズ進行(表示クラスに基づく) ---
        let heartLoss = heartLoss(for: engagement, config: config)
        let progressAdd = phaseProgress(for: engagement, config: config)

        // --- フェーズ進行 ---
        newState.phaseProgress += progressAdd
        var phaseAdvanced = false
        if newState.phaseProgress >= config.phaseAdvanceThreshold, let nextPhase = newState.currentPhase.next {
            newState.currentPhase = nextPhase
            newState.phaseProgress = 0
            phaseAdvanced = true
            sorryGain += config.phaseAdvanceBonus
        }

        // --- ゲージ適用(クランプ) ---
        let oldSorry = newState.sorryGauge
        let oldHeart = newState.heartGauge
        newState.sorryGauge = clamp(newState.sorryGauge + sorryGain, lower: 0, upper: config.sorryMax)
        newState.heartGauge = clamp(newState.heartGauge - heartLoss, lower: 0, upper: config.heartMax)
        let sorryDelta = newState.sorryGauge - oldSorry
        let heartDelta = newState.heartGauge - oldHeart

        // --- ターン・履歴の更新 ---
        newState.turnCount += 1
        newState.recentCategories.append(chosen.category)
        if newState.recentCategories.count > config.recentWindow {
            newState.recentCategories.removeFirst(newState.recentCategories.count - config.recentWindow)
        }
        newState.lastSuggestionId = chosen.id

        // --- 勝敗判定(勝利を優先 = 終了間際でも謝罪させれば勝ち) ---
        if newState.sorryGauge >= config.sorryMax {
            newState.status = .won
        } else if newState.heartGauge <= 0 {
            newState.status = .lost(.heartEmpty)
        } else if newState.turnCount >= newState.maxTurns {
            newState.status = .lost(.turnLimit)
        } else {
            newState.status = .playing
        }

        return TurnResult(
            newState: newState,
            chosen: chosen,
            aiReplyText: chosen.aiReply,
            sorryDelta: sorryDelta,
            heartDelta: heartDelta,
            phaseAdvanced: phaseAdvanced,
            engagement: engagement
        )
    }

    // MARK: - 提示するサジェストの選定
    /// 現在フェーズに噛み合う「正しい手」を必ず 1 つ以上含めつつ、他フェーズ/他カテゴリを
    /// 混ぜて提示する。プレイヤーが正解を見抜く必要があるよう、UI には噛み合い情報を出さない。
    static func presentation<G: RandomNumberGenerator>(
        state: GameState,
        topic: Topic,
        config: GameConfig,
        using rng: inout G
    ) -> [Suggestion] {
        let pool = topic.suggestions
        guard !pool.isEmpty else { return [] }

        let count = max(config.minSuggestionsPerTurn,
                        min(config.suggestionsPerTurn, pool.count))

        // 直前に選んだ手は出しにくくする(同手連投を UI レベルでも抑制)。
        let avoid = state.lastSuggestionId

        let aligned = pool.filter { $0.targetPhase == state.currentPhase && $0.id != avoid }
        let others  = pool.filter { $0.targetPhase != state.currentPhase && $0.id != avoid }

        var picked: [Suggestion] = []

        // 1) 噛み合う手を最低 1 つ(あれば。急所を含むよう少し優先)。
        var alignedShuffled = aligned.shuffled(using: &rng)
        alignedShuffled.sort { ($0.isWeakpoint ? 0 : 1) < ($1.isWeakpoint ? 0 : 1) }
        if let first = alignedShuffled.first {
            picked.append(first)
        }

        // 2) 残りを「噛み合う手の残り + 他フェーズ」からシャッフルして補充。
        var rest = (Array(alignedShuffled.dropFirst()) + others).shuffled(using: &rng)
        while picked.count < count, !rest.isEmpty {
            picked.append(rest.removeFirst())
        }

        // 3) それでも足りなければ avoid も含めて補充(プールが小さいお題の保険)。
        if picked.count < count {
            let fallback = pool.filter { sug in !picked.contains(where: { $0.id == sug.id }) }
                               .shuffled(using: &rng)
            for sug in fallback where picked.count < count {
                picked.append(sug)
            }
        }

        return picked.shuffled(using: &rng)
    }

    /// 乱数源を指定しない実行時向けの簡便版。
    static func presentation(state: GameState, topic: Topic, config: GameConfig) -> [Suggestion] {
        var rng = SystemRandomNumberGenerator()
        return presentation(state: state, topic: topic, config: config, using: &rng)
    }

    // MARK: - 称号判定
    /// クリアターン数に応じて最も上位(maxTurns が小さい条件)の称号を返す。
    static func awardedTitle(turns: Int, titles: [TitleDef]) -> TitleDef? {
        let qualifying = titles.filter { ($0.maxTurns ?? Int.max) >= turns }
        // 条件 maxTurns が小さいほど上位。満たす中で最小の maxTurns を選ぶ。
        return qualifying.min { ($0.maxTurns ?? Int.max) < ($1.maxTurns ?? Int.max) }
    }

    // MARK: - 内部ヘルパ
    private static func decayFactor(for chosen: Suggestion, state: GameState, config: GameConfig) -> Double {
        var consecutive = 0
        for cat in state.recentCategories.reversed() {
            if cat == chosen.category { consecutive += 1 } else { break }
        }
        var factor = pow(config.repeatDecayFactor, Double(consecutive))
        if state.lastSuggestionId == chosen.id {
            factor *= config.sameSuggestionDecay
        }
        return factor
    }

    private static func baseEngagement(for chosen: Suggestion, currentPhase: DebatePhase) -> Engagement {
        if chosen.givesExcuse { return .backfire }
        if chosen.targetPhase == currentPhase {
            return chosen.isWeakpoint ? .weakpoint : .aligned
        }
        let diff = abs(chosen.targetPhase.order - currentPhase.order)
        return diff == 1 ? .glance : .misaligned
    }

    private static func classSorry(_ engagement: Engagement, config: GameConfig) -> Int {
        switch engagement {
        case .weakpoint:  return config.weakpointSorry
        case .aligned:    return config.alignedSorry
        case .glance:     return config.glanceSorry
        case .misaligned: return config.misalignedSorry
        case .backfire:   return config.misalignedSorry
        case .repeated:   return config.misalignedSorry
        }
    }

    private static func heartLoss(for engagement: Engagement, config: GameConfig) -> Int {
        let base = config.passiveHeartDrain
        switch engagement {
        case .weakpoint, .aligned: return base + config.heartLossAligned
        case .glance:              return base + config.heartLossMisaligned / 2
        case .misaligned:          return base + config.heartLossMisaligned
        case .repeated:            return base + config.heartLossMisaligned
        case .backfire:            return base + config.heartLossBackfire
        }
    }

    private static func phaseProgress(for engagement: Engagement, config: GameConfig) -> Int {
        switch engagement {
        case .weakpoint: return config.weakpointProgress
        case .aligned:   return config.alignedProgress
        default:         return 0
        }
    }

    private static func clamp(_ value: Int, lower: Int, upper: Int) -> Int {
        min(upper, max(lower, value))
    }
}
