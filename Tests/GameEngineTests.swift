import XCTest
@testable import SorryNotSorry

/// テスト仕様書 04 §1「コアロジック」観点を決定的に検証する。
/// GameEngine は純粋関数の集合なので、Topic / Suggestion をテスト内で直接構築し、
/// ContentRepository(バンドル JSON)に一切依存させない。
final class GameEngineTests: XCTestCase {

    // MARK: - 決定的乱数源
    //
    // presentation() の検証では SystemRandomNumberGenerator を使うと結果が再現しない。
    // 線形合同法(LCG)でシード可能な決定的ジェネレータを用意する。
    struct SeededGenerator: RandomNumberGenerator {
        private var state: UInt64
        init(seed: UInt64) {
            // 0 シードでも縮退しないよう定数で撹拌。
            self.state = seed ^ 0x9E3779B97F4A7C15
        }
        mutating func next() -> UInt64 {
            // SplitMix64
            state &+= 0x9E3779B97F4A7C15
            var z = state
            z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
            z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
            return z ^ (z >> 31)
        }
    }

    // MARK: - テスト用フィクスチャ
    //
    // 4 フェーズ全てに「噛み合う手」を 1 つ以上持つお題を組み立てる。
    // フェーズ判定・連投減衰・フェーズ進行を狙って検証できるよう、カテゴリと
    // targetPhase を意図的に配置している。
    private func makeSuggestion(
        id: String,
        category: CardCategory = .pressure,
        targetPhase: DebatePhase,
        baseEffect: Int = 10,
        isWeakpoint: Bool = false,
        givesExcuse: Bool = false
    ) -> Suggestion {
        Suggestion(
            id: id,
            text: "テスト発話 \(id)",
            category: category,
            targetPhase: targetPhase,
            baseEffect: baseEffect,
            isWeakpoint: isWeakpoint,
            aiReply: "AI 返答 \(id)",
            givesExcuse: givesExcuse
        )
    }

    private func makeTopic(suggestions: [Suggestion]) -> Topic {
        Topic(
            id: "test_topic",
            title: "テストお題",
            situation: "状況説明テキスト。",
            evidence: ["証拠1", "証拠2"],
            weaknessKeywords: ["弱点"],
            phaseScripts: [
                PhaseScript(phase: .ethos, aiOpening: "口上 ethos"),
                PhaseScript(phase: .deflection, aiOpening: "口上 deflection"),
                PhaseScript(phase: .shiftBlame, aiOpening: "口上 shiftBlame"),
                PhaseScript(phase: .resignation, aiOpening: "口上 resignation")
            ],
            suggestions: suggestions,
            winQuotes: ["……申し訳ございませんでした。", "……も、申し訳……。"]
        )
    }

    /// 各フェーズに噛み合う手と、ズレた手・急所手・悪手を一通り含む標準フィクスチャ。
    private func standardTopic() -> Topic {
        makeTopic(suggestions: [
            // ethos に噛み合う(通常 / 急所)
            makeSuggestion(id: "e_aligned", category: .pressure, targetPhase: .ethos, baseEffect: 10),
            makeSuggestion(id: "e_weak", category: .evidence, targetPhase: .ethos, baseEffect: 12, isWeakpoint: true),
            // deflection に噛み合う
            makeSuggestion(id: "d_aligned", category: .logic, targetPhase: .deflection, baseEffect: 10),
            // shiftBlame に噛み合う
            makeSuggestion(id: "b_aligned", category: .timeline, targetPhase: .shiftBlame, baseEffect: 10),
            // resignation に噛み合う(トドメ)
            makeSuggestion(id: "r_aligned", category: .pressure, targetPhase: .resignation, baseEffect: 10),
            // 悪手(口実を与える)
            makeSuggestion(id: "x_excuse", category: .emotion, targetPhase: .ethos, baseEffect: 8, givesExcuse: true)
        ])
    }

    // MARK: - 1.1.1 噛み合い: 現フェーズに合う手は大きく、ズレた手はほぼ増えない

    func testAlignedMoveGainsMuchMoreThanMisaligned() {
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config) // currentPhase == .ethos

        let aligned = topic.suggestions.first { $0.id == "e_aligned" }!
        // resignation 向けの手は ethos からはフェーズ距離が遠く misaligned 扱い。
        let misaligned = topic.suggestions.first { $0.id == "r_aligned" }!

        let alignedResult = GameEngine.resolve(state: state, chosen: aligned, topic: topic, config: config)
        let misalignedResult = GameEngine.resolve(state: state, chosen: misaligned, topic: topic, config: config)

        XCTAssertEqual(alignedResult.engagement, .aligned)
        XCTAssertEqual(misalignedResult.engagement, .misaligned)
        XCTAssertGreaterThan(alignedResult.sorryDelta, misalignedResult.sorryDelta,
                             "噛み合う手はズレた手より謝罪ゲージを大きく増やすべき")
        // ズレた手はほぼ増えない(misalignedSorry=1 ベース)。
        XCTAssertLessThanOrEqual(misalignedResult.sorryDelta, 2)
        XCTAssertGreaterThanOrEqual(alignedResult.sorryDelta, config.alignedSorry)
    }

    func testWeakpointGainsMoreThanNormalAligned() {
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config) // .ethos

        let aligned = topic.suggestions.first { $0.id == "e_aligned" }!  // baseEffect 10
        let weak = topic.suggestions.first { $0.id == "e_weak" }!        // baseEffect 12, isWeakpoint

        let alignedResult = GameEngine.resolve(state: state, chosen: aligned, topic: topic, config: config)
        let weakResult = GameEngine.resolve(state: state, chosen: weak, topic: topic, config: config)

        XCTAssertEqual(weakResult.engagement, .weakpoint)
        XCTAssertEqual(alignedResult.engagement, .aligned)
        XCTAssertGreaterThan(weakResult.sorryDelta, alignedResult.sorryDelta,
                             "急所手は通常の噛み合う手より増加が大きいべき")
    }

    // MARK: - 1.1.1(最重要) 連投減衰: 同一カテゴリ/同一サジェストの連投は逓減し .repeated に落ちる

    func testSameCategoryConsecutiveDecays() {
        // 同一カテゴリ・別 id の手を連投すると、減衰係数の累乗でゲージ増加が逓減する。
        let s1 = makeSuggestion(id: "a1", category: .evidence, targetPhase: .ethos, baseEffect: 10)
        let s2 = makeSuggestion(id: "a2", category: .evidence, targetPhase: .ethos, baseEffect: 10)
        let s3 = makeSuggestion(id: "a3", category: .evidence, targetPhase: .ethos, baseEffect: 10)
        let topic = makeTopic(suggestions: [s1, s2, s3])
        var config = GameConfig.default
        // フェーズが進むと判定が変わるので、この検証では進ませない閾値にする。
        config.phaseAdvanceThreshold = 999

        var state = GameEngine.makeInitialState(topic: topic, config: config)

        let r1 = GameEngine.resolve(state: state, chosen: s1, topic: topic, config: config)
        state = r1.newState
        let r2 = GameEngine.resolve(state: state, chosen: s2, topic: topic, config: config)
        state = r2.newState
        let r3 = GameEngine.resolve(state: state, chosen: s3, topic: topic, config: config)

        XCTAssertGreaterThan(r1.sorryDelta, r2.sorryDelta, "2 手目(同カテゴリ連投)は逓減すべき")
        XCTAssertGreaterThanOrEqual(r2.sorryDelta, r3.sorryDelta, "3 手目はさらに逓減すべき")
    }

    func testSameSuggestionRepeatedBecomesRepeatedEngagement() {
        // まったく同じ手(同 id)を繰り返すと sameSuggestionDecay も掛かり、
        // やがて減衰係数が repeatedThreshold を下回って engagement == .repeated になる。
        let s = makeSuggestion(id: "same", category: .evidence, targetPhase: .ethos, baseEffect: 10)
        let topic = makeTopic(suggestions: [s])
        var config = GameConfig.default
        config.phaseAdvanceThreshold = 999 // フェーズを進めず純粋に減衰だけ見る。

        var state = GameEngine.makeInitialState(topic: topic, config: config)

        let r1 = GameEngine.resolve(state: state, chosen: s, topic: topic, config: config)
        state = r1.newState
        // 初手は減衰履歴なし → 通常の噛み合い(.aligned)。
        XCTAssertEqual(r1.engagement, .aligned)

        // 同じ手を連投し続け、いずれ .repeated に落ちることを確認(無限ループ防止に上限つき)。
        var becameRepeated = false
        for _ in 0..<6 {
            let r = GameEngine.resolve(state: state, chosen: s, topic: topic, config: config)
            state = r.newState
            if r.engagement == .repeated {
                becameRepeated = true
                break
            }
        }
        XCTAssertTrue(becameRepeated, "同一サジェストの連投はやがて .repeated(躱される)に落ちるべき")
    }

    func testFirstMoveIsNotRepeated() {
        // 初手は減衰履歴が無いので .repeated にならないことの対照確認。
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config)
        let aligned = topic.suggestions.first { $0.id == "e_aligned" }!
        let result = GameEngine.resolve(state: state, chosen: aligned, topic: topic, config: config)
        XCTAssertNotEqual(result.engagement, .repeated)
    }

    // MARK: - フェーズ進行: 噛み合う手を閾値回数選ぶと next に進む

    func testPhaseAdvancesThroughAllStages() {
        // 各フェーズで噛み合う手を選び続けると ethos→deflection→shiftBlame→resignation と進む。
        // 連投減衰でフェーズが詰まないよう、フェーズごとにカテゴリを変えたお題を使う。
        let topic = makeTopic(suggestions: [
            makeSuggestion(id: "p_ethos", category: .pressure, targetPhase: .ethos, baseEffect: 10),
            makeSuggestion(id: "p_defl", category: .evidence, targetPhase: .deflection, baseEffect: 10),
            makeSuggestion(id: "p_blame", category: .logic, targetPhase: .shiftBlame, baseEffect: 10),
            makeSuggestion(id: "p_resi", category: .timeline, targetPhase: .resignation, baseEffect: 10)
        ])
        var config = GameConfig.default
        // 進行を素直に検証するため閾値=2、aligned 進行=1(=2 手で 1 段)。default のまま。
        config = .default

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        XCTAssertEqual(state.currentPhase, .ethos)

        func driveUntilAdvance(suggestion: Suggestion, fromPhase: DebatePhase, toPhase: DebatePhase) {
            var advanced = false
            for _ in 0..<10 {
                let r = GameEngine.resolve(state: state, chosen: suggestion, topic: topic, config: config)
                state = r.newState
                if r.phaseAdvanced {
                    advanced = true
                    XCTAssertEqual(state.currentPhase, toPhase)
                    break
                }
                guard state.status == .playing else { break }
            }
            XCTAssertTrue(advanced, "\(fromPhase) から \(toPhase) へ進行すべき")
        }

        let ethosMove = topic.suggestions.first { $0.id == "p_ethos" }!
        driveUntilAdvance(suggestion: ethosMove, fromPhase: .ethos, toPhase: .deflection)

        let deflMove = topic.suggestions.first { $0.id == "p_defl" }!
        driveUntilAdvance(suggestion: deflMove, fromPhase: .deflection, toPhase: .shiftBlame)

        let blameMove = topic.suggestions.first { $0.id == "p_blame" }!
        driveUntilAdvance(suggestion: blameMove, fromPhase: .shiftBlame, toPhase: .resignation)
    }

    func testPhaseAdvanceSetsFlagAndBonus() {
        // phaseAdvanced == true のターンは進行ボーナスが乗る(=同条件の非進行ターンより多い)。
        let topic = makeTopic(suggestions: [
            makeSuggestion(id: "p1", category: .pressure, targetPhase: .ethos, baseEffect: 10),
            makeSuggestion(id: "p2", category: .evidence, targetPhase: .ethos, baseEffect: 10)
        ])
        // この検証は「2 手の aligned で 1 段進む」挙動を見るため閾値を明示的に 2 にする
        // (既定は 1 = 一手詰め)。
        var config = GameConfig.default
        config.phaseAdvanceThreshold = 2 // alignedProgress 1 なので 2 手で到達

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        let m1 = topic.suggestions.first { $0.id == "p1" }!
        let m2 = topic.suggestions.first { $0.id == "p2" }!

        let r1 = GameEngine.resolve(state: state, chosen: m1, topic: topic, config: config)
        XCTAssertFalse(r1.phaseAdvanced)
        state = r1.newState

        let r2 = GameEngine.resolve(state: state, chosen: m2, topic: topic, config: config)
        XCTAssertTrue(r2.phaseAdvanced, "2 手の aligned で閾値に到達しフェーズが進むべき")
        XCTAssertEqual(r2.newState.currentPhase, .deflection)
        // 進行ボーナスにより、同じ aligned でも進行ターンの方が増加が大きい。
        XCTAssertGreaterThan(r2.sorryDelta, r1.sorryDelta)
    }

    // MARK: - 悪手: givesExcuse は backfire で心臓を大きく削る

    func testGivesExcuseBackfiresAndDrainsHeart() {
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config)

        let excuse = topic.suggestions.first { $0.id == "x_excuse" }!
        let aligned = topic.suggestions.first { $0.id == "e_aligned" }!

        let excuseResult = GameEngine.resolve(state: state, chosen: excuse, topic: topic, config: config)
        let alignedResult = GameEngine.resolve(state: state, chosen: aligned, topic: topic, config: config)

        XCTAssertEqual(excuseResult.engagement, .backfire)
        XCTAssertLessThan(excuseResult.heartDelta, 0, "backfire は心臓を削る(マイナス delta)")
        // backfire の心臓ロスは噛み合う手より明確に大きい。
        XCTAssertLessThan(excuseResult.heartDelta, alignedResult.heartDelta)
        let expectedLoss = config.passiveHeartDrain + config.heartLossBackfire
        XCTAssertEqual(excuseResult.heartDelta, -expectedLoss)
    }

    // MARK: - 勝利: sorryGauge が上限で .won(is_surrender)

    func testReachingSorryMaxWins() {
        // 急所手をシード状態の高い sorryGauge から 1 手で押し切り、.won になることを確認。
        let weak = makeSuggestion(id: "w", category: .evidence, targetPhase: .ethos, baseEffect: 12, isWeakpoint: true)
        let topic = makeTopic(suggestions: [weak])
        let config = GameConfig.default

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        state.sorryGauge = config.sorryMax - 1 // あと 1 で勝ち

        let result = GameEngine.resolve(state: state, chosen: weak, topic: topic, config: config)

        XCTAssertEqual(result.newState.status, .won)
        XCTAssertTrue(result.isSurrender, "上限到達は is_surrender(降参=勝利)")
        XCTAssertEqual(result.newState.sorryGauge, config.sorryMax, "ゲージは上限でクランプされる")
    }

    func testWinTakesPriorityOverTurnLimit() {
        // 最終ターンで謝罪させた場合、ターン上限敗北より勝利が優先される。
        let weak = makeSuggestion(id: "w", category: .evidence, targetPhase: .ethos, baseEffect: 12, isWeakpoint: true)
        let topic = makeTopic(suggestions: [weak])
        var config = GameConfig.default
        config.maxTurns = 1

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        state.sorryGauge = config.sorryMax - 1

        let result = GameEngine.resolve(state: state, chosen: weak, topic: topic, config: config)
        XCTAssertEqual(result.newState.turnCount, config.maxTurns)
        XCTAssertEqual(result.newState.status, .won, "決着間際でも謝罪させれば勝ち")
    }

    // MARK: - 敗北: 心臓 0 で .heartEmpty / ターン上限で .turnLimit

    func testHeartEmptyLoses() {
        let excuse = makeSuggestion(id: "x", category: .emotion, targetPhase: .ethos, baseEffect: 8, givesExcuse: true)
        let topic = makeTopic(suggestions: [excuse])
        let config = GameConfig.default

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        state.heartGauge = 1 // 次の被弾で 0 以下に

        let result = GameEngine.resolve(state: state, chosen: excuse, topic: topic, config: config)

        XCTAssertEqual(result.newState.heartGauge, 0, "心臓は 0 でクランプ")
        XCTAssertEqual(result.newState.status, .lost(.heartEmpty))
        XCTAssertEqual(result.defeat, .heartEmpty)
    }

    func testTurnLimitLoses() {
        // ズレた手で勝てず、ターン上限に達したら .turnLimit 敗北(無限ループ安全弁)。
        let misaligned = makeSuggestion(id: "m", category: .pressure, targetPhase: .resignation, baseEffect: 6)
        // ethos 状態で resignation 向けの手 = misaligned。
        let topic = makeTopic(suggestions: [misaligned])
        var config = GameConfig.default
        config.maxTurns = 3
        config.passiveHeartDrain = 0    // 心臓では負けないようにする
        config.heartLossMisaligned = 0

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        var result: TurnResult!
        for _ in 0..<config.maxTurns {
            result = GameEngine.resolve(state: state, chosen: misaligned, topic: topic, config: config)
            state = result.newState
        }
        XCTAssertEqual(state.turnCount, config.maxTurns)
        XCTAssertEqual(state.status, .lost(.turnLimit))
        XCTAssertEqual(result.defeat, .turnLimit)
    }

    // MARK: - 決着後は no-op(playing 以外で resolve しても壊れない)

    func testResolveAfterFinishIsNoOp() {
        let weak = makeSuggestion(id: "w", category: .evidence, targetPhase: .ethos, baseEffect: 12, isWeakpoint: true)
        let topic = makeTopic(suggestions: [weak])
        let config = GameConfig.default

        var state = GameEngine.makeInitialState(topic: topic, config: config)
        state.sorryGauge = config.sorryMax - 1
        let won = GameEngine.resolve(state: state, chosen: weak, topic: topic, config: config)
        XCTAssertEqual(won.newState.status, .won)

        // 決着後に再度 resolve しても状態は変わらない。
        let after = GameEngine.resolve(state: won.newState, chosen: weak, topic: topic, config: config)
        XCTAssertEqual(after.newState, won.newState, "playing 以外での resolve は no-op であるべき")
        XCTAssertEqual(after.sorryDelta, 0)
        XCTAssertEqual(after.heartDelta, 0)
        XCTAssertFalse(after.phaseAdvanced)
    }

    // MARK: - 称号: ターン数に応じ最上位称号を返す

    func testAwardedTitleSelectsBestForTurns() {
        let titles = [
            TitleDef(id: "rookie", name: "クレーマー見習い", descriptionText: "とりあえず勝った。", maxTurns: nil),
            TitleDef(id: "second_dan", name: "クレーマー二段", descriptionText: "そこそこ。", maxTurns: 9),
            TitleDef(id: "debate_king", name: "論破王", descriptionText: "言葉を失った。", maxTurns: 6),
            TitleDef(id: "god", name: "謝罪の神", descriptionText: "光速。", maxTurns: 4)
        ]

        // 3 ターン: すべての条件を満たす中で最小 maxTurns = 4(神)。
        XCTAssertEqual(GameEngine.awardedTitle(turns: 3, titles: titles)?.id, "god")
        // 5 ターン: 神(<=4)は外れ、論破王(<=6)が最上位。
        XCTAssertEqual(GameEngine.awardedTitle(turns: 5, titles: titles)?.id, "debate_king")
        // 8 ターン: 二段(<=9)が最上位。
        XCTAssertEqual(GameEngine.awardedTitle(turns: 8, titles: titles)?.id, "second_dan")
        // 20 ターン: 条件付きはすべて外れ、無条件(nil)の見習いのみ。
        XCTAssertEqual(GameEngine.awardedTitle(turns: 20, titles: titles)?.id, "rookie")
    }

    // MARK: - presentation: 現フェーズに噛み合う手を最低 1 つ含む(決定的)

    func testPresentationAlwaysIncludesAlignedMoveDeterministically() {
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config) // .ethos

        // シードを複数振っても、毎回 ethos に噛み合う手が必ず含まれることを確認。
        for seed: UInt64 in [0, 1, 7, 42, 1234, 99999] {
            var rng = SeededGenerator(seed: seed)
            let presented = GameEngine.presentation(state: state, topic: topic, config: config, using: &rng)

            XCTAssertGreaterThanOrEqual(presented.count, config.minSuggestionsPerTurn)
            XCTAssertLessThanOrEqual(presented.count, config.suggestionsPerTurn)

            let hasAligned = presented.contains { $0.targetPhase == state.currentPhase }
            XCTAssertTrue(hasAligned, "seed=\(seed): 現フェーズに噛み合う手を最低 1 つ含むべき")

            // 提示は重複なし。
            let ids = presented.map { $0.id }
            XCTAssertEqual(Set(ids).count, ids.count, "seed=\(seed): 提示に重複があってはならない")
        }
    }

    func testPresentationIsReproducibleForSameSeed() {
        let topic = standardTopic()
        let config = GameConfig.default
        let state = GameEngine.makeInitialState(topic: topic, config: config)

        var rngA = SeededGenerator(seed: 2026)
        var rngB = SeededGenerator(seed: 2026)
        let a = GameEngine.presentation(state: state, topic: topic, config: config, using: &rngA)
        let b = GameEngine.presentation(state: state, topic: topic, config: config, using: &rngB)

        XCTAssertEqual(a.map { $0.id }, b.map { $0.id }, "同一シードなら提示順まで一致(決定的)")
    }
}
