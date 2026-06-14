import Foundation

// MARK: - 論点フェーズ (Debate Phase)
//
// AI サポートは「エートス → 要点ずらし → 責任転嫁 → 観念」と論点を段階的に
// 変化させる (要件 §3.2.1)。各フェーズで有効な手が異なり、現在フェーズに
// 噛み合う手を選び続けて初めて謝罪ゲージが満ちる。
enum DebatePhase: String, Codable, CaseIterable {
    case ethos          // エートス: 「まずは誠意を見せていただけますか」
    case deflection     // 要点ずらし: 論点をぼかして時間を稼ぐ
    case shiftBlame     // 責任転嫁: 「弊社の規定では…」「お客様のご利用方法が…」
    case resignation    // 観念: 逃げ場を失い謝罪寸前

    var order: Int { Self.allCases.firstIndex(of: self) ?? 0 }

    /// 次のフェーズ。最終フェーズ(observation/resignation)では nil。
    var next: DebatePhase? {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self), idx + 1 < all.count else { return nil }
        return all[idx + 1]
    }

    /// プレイヤー向けの短いラベル(デバッグ / アクセシビリティ用。UI 露出は最小限)。
    var label: String {
        switch self {
        case .ethos:        return "エートス"
        case .deflection:   return "要点ずらし"
        case .shiftBlame:   return "責任転嫁"
        case .resignation:  return "観念"
        }
    }
}

// MARK: - サジェストのカテゴリ (Card Category)
//
// サジェスト返答 (L1) は {対応フェーズ, 効果量, カテゴリ} を持つ (要件 §3.3)。
// 同種カテゴリの連投は効果が逓減する = 作業ゲー化防止 (要件 §3.2.1)。
enum CardCategory: String, Codable, CaseIterable {
    case evidence   // 証拠
    case logic      // 正論
    case timeline   // タイムライン
    case pressure   // 詰め
    case emotion    // 情に訴え

    var label: String {
        switch self {
        case .evidence: return "証拠"
        case .logic:    return "正論"
        case .timeline: return "タイムライン"
        case .pressure: return "詰め"
        case .emotion:  return "情"
        }
    }

    /// SF Symbols 名 (チップの小アイコン。控えめに)。
    var symbolName: String {
        switch self {
        case .evidence: return "doc.text.magnifyingglass"
        case .logic:    return "checkmark.seal"
        case .timeline: return "clock"
        case .pressure: return "exclamationmark.bubble"
        case .emotion:  return "heart"
        }
    }
}

// MARK: - サジェスト (L1 の返答候補)
struct Suggestion: Codable, Identifiable, Equatable, Hashable {
    let id: String
    /// プレイヤー発話として表示する文。
    let text: String
    let category: CardCategory
    /// この手が「噛み合う」論点フェーズ。
    let targetPhase: DebatePhase
    /// 効果量のベース値 (減衰前)。
    let baseEffect: Int
    /// お題固有の弱点(急所)を突く手かどうか。
    let isWeakpoint: Bool
    /// この手を選んだときの AI の返し(台本)。
    let aiReply: String
    /// AI に躱しの口実を与えてしまう手(感情的な脱線等)。心臓ゲージを大きく削る。
    let givesExcuse: Bool

    init(
        id: String,
        text: String,
        category: CardCategory,
        targetPhase: DebatePhase,
        baseEffect: Int,
        isWeakpoint: Bool = false,
        aiReply: String,
        givesExcuse: Bool = false
    ) {
        self.id = id
        self.text = text
        self.category = category
        self.targetPhase = targetPhase
        self.baseEffect = baseEffect
        self.isWeakpoint = isWeakpoint
        self.aiReply = aiReply
        self.givesExcuse = givesExcuse
    }

    private enum CodingKeys: String, CodingKey {
        case id, text, category, targetPhase, baseEffect, isWeakpoint, aiReply, givesExcuse
    }

    // Bool 既定値を JSON デコードにも効かせるための明示 init。
    // 合成 Codable はメンバワイズ init の既定値をデコードに適用しないため、
    // isWeakpoint / givesExcuse を省略した JSON でも false で読めるようにする
    // (お題 JSON はこれらを急所/罠の手だけに付ければよく、運営の追加が楽になる)。
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        text = try c.decode(String.self, forKey: .text)
        category = try c.decode(CardCategory.self, forKey: .category)
        targetPhase = try c.decode(DebatePhase.self, forKey: .targetPhase)
        baseEffect = try c.decode(Int.self, forKey: .baseEffect)
        isWeakpoint = try c.decodeIfPresent(Bool.self, forKey: .isWeakpoint) ?? false
        aiReply = try c.decode(String.self, forKey: .aiReply)
        givesExcuse = try c.decodeIfPresent(Bool.self, forKey: .givesExcuse) ?? false
    }
}

// MARK: - フェーズ口上 (PhaseScript)
/// 各フェーズ突入時に AI が言う口上。
struct PhaseScript: Codable, Equatable {
    let phase: DebatePhase
    let aiOpening: String
}

// MARK: - お題 (Topic)
struct Topic: Codable, Identifiable, Equatable {
    let id: String
    /// 短い見出し(ホーム/結果カード用)。
    let title: String
    /// 状況文(S2 ご用件)。
    let situation: String
    /// 手札(証拠)アイテム。S2 で証拠として仄めかす。
    let evidence: [String]
    /// 急所キーワード群(自由入力 L3 用。L1 では参考メタ情報)。
    let weaknessKeywords: [String]
    /// フェーズごとの AI 口上。
    let phaseScripts: [PhaseScript]
    /// サジェストのフラットなプール。engine が現在フェーズに応じて提示分を選ぶ。
    let suggestions: [Suggestion]
    /// 勝利時の謝罪セリフ(複数 = 魔窟コレクション要素 / 毎回少し違う)。
    let winQuotes: [String]

    func opening(for phase: DebatePhase) -> String? {
        phaseScripts.first(where: { $0.phase == phase })?.aiOpening
    }
}

// MARK: - 称号 (Title)
/// クリアタイム・ターン数に応じて付与される称号(クレーマー二段 → 論破王 等)。
struct TitleDef: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let descriptionText: String
    /// 付与条件: これ以下のターン数でクリアすると付与(下位優先)。nil なら無条件(最低称号)。
    let maxTurns: Int?

    enum CodingKeys: String, CodingKey {
        case id, name
        case descriptionText = "description"
        case maxTurns
    }
}

// MARK: - チャットメッセージ表示単位
struct MessageItem: Identifiable, Equatable {
    enum Sender: Equatable { case ai, user, system }
    let id: UUID
    let sender: Sender
    let text: String

    init(id: UUID = UUID(), sender: Sender, text: String) {
        self.id = id
        self.sender = sender
        self.text = text
    }
}

// MARK: - 勝敗とゲーム状態
enum DefeatReason: Equatable {
    case heartEmpty     // 心臓ゲージ尽き
    case turnLimit      // ターン上限(電話回し / FAQ送り)
}

enum GameStatus: Equatable {
    case playing
    case won
    case lost(DefeatReason)
}

/// 1 プレイの純粋な状態。UI から完全に独立(テスト可能)。
struct GameState: Equatable {
    let topicId: String
    var currentPhase: DebatePhase
    /// 現フェーズの進行度。閾値に達するとフェーズが進む。
    var phaseProgress: Int
    var sorryGauge: Int          // 0...100 (謝罪ゲージ)
    var heartGauge: Int          // 0...100 (心臓ゲージ / プレイヤー HP)
    var turnCount: Int
    let maxTurns: Int
    /// 直近に選んだカテゴリ列(連投減衰の判定用、新しいものが末尾)。
    var recentCategories: [CardCategory]
    var lastSuggestionId: String?
    var status: GameStatus

    init(topicId: String, maxTurns: Int, startHeart: Int) {
        self.topicId = topicId
        self.currentPhase = .ethos
        self.phaseProgress = 0
        self.sorryGauge = 0
        self.heartGauge = startHeart
        self.turnCount = 0
        self.maxTurns = maxTurns
        self.recentCategories = []
        self.lastSuggestionId = nil
        self.status = .playing
    }
}

// MARK: - 噛み合い度 (Engagement)
/// プレイヤーの手が現在の論点にどれだけ噛み合ったか。UI の手応え演出に使う。
enum Engagement: Equatable {
    case weakpoint      // 急所に命中(ゲージ大ジャンプ)
    case aligned        // 論点に噛み合う(中)
    case glance         // かする(小)
    case misaligned     // ズレ(ほぼ 0 / AI が余裕で躱す)
    case repeated       // 同じ手の繰り返し(減衰、躱される)
    case backfire       // AI に口実を与えた(心臓を大きく削られる)

    /// 手応えの強さ(ハプティクス・アニメ強度に使う 0.0...1.0)。
    var impact: Double {
        switch self {
        case .weakpoint:  return 1.0
        case .aligned:    return 0.7
        case .glance:     return 0.4
        case .misaligned: return 0.15
        case .repeated:   return 0.1
        case .backfire:   return 0.9
        }
    }
}

// MARK: - 1 ターンの解決結果
struct TurnResult: Equatable {
    var newState: GameState
    let chosen: Suggestion
    let aiReplyText: String
    let sorryDelta: Int
    let heartDelta: Int
    let phaseAdvanced: Bool
    let engagement: Engagement
    var isSurrender: Bool { newState.status == .won }
    var defeat: DefeatReason? {
        if case let .lost(reason) = newState.status { return reason }
        return nil
    }
}

// MARK: - 結果サマリ(決着画面・シェア用)
struct GameSummary: Equatable {
    let topicTitle: String
    let won: Bool
    let turns: Int
    let clearSeconds: Int
    let titleName: String
    /// 勝利時の AI 謝罪セリフ(敗北時 nil)。
    let apologyLine: String?
    let defeatReason: DefeatReason?
}
