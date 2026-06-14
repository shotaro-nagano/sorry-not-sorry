import Foundation

/// ゲームバランスの調整ノブを 1 箇所に集約 (実装指示 §7 / 要件 §10)。
/// プレイテストで触る数値はすべてここ。ロジック本体(GameEngine)には数値リテラルを置かない。
struct GameConfig: Equatable {

    // MARK: ゲージ上限
    var sorryMax: Int = 100
    var heartMax: Int = 100
    var startHeart: Int = 100

    // MARK: ターン
    /// ターン上限。超えると敗北(電話回し)。安全弁も兼ねる(無限ループ防止 / テスト仕様 1.1)。
    var maxTurns: Int = 12

    // MARK: 謝罪ゲージ増加量(噛み合い度別。減衰前のベース係数に baseEffect を掛ける)
    /// 急所命中。「お題ごとの弱点」を現フェーズで突いたとき。
    var weakpointSorry: Int = 26
    /// 論点に噛み合う手(現フェーズに対応)。
    var alignedSorry: Int = 14
    /// かする(隣接フェーズ等、惜しい)。
    var glanceSorry: Int = 5
    /// ズレ(噛み合わない)。ほぼ動かない。
    var misalignedSorry: Int = 1
    /// フェーズが進行したときの追加ボーナス。フェーズ突破が謝罪ゲージの主動力。
    var phaseAdvanceBonus: Int = 10
    /// 噛み合う手(aligned/weakpoint)の謝罪増加の最低保証。減衰しても完全には 0 にしない
    /// = 同手連投は「効きにくくなる」が「詰まない」(作業ゲー化を防ぎつつ必ずクリア可能に)。
    var alignedSorryFloor: Int = 4

    // MARK: 心臓ゲージ(プレイヤー HP)変化量
    /// 毎ターンの受動ドレイン(時間経過。理不尽に晒される疲弊)。
    var passiveHeartDrain: Int = 2
    /// ズレた手で AI に余裕で躱されたとき。
    var heartLossMisaligned: Int = 6
    /// AI に口実を与えた(感情的脱線等)とき。正論で反撃され大きく削られる。
    var heartLossBackfire: Int = 18
    /// 噛み合った手では心臓はほぼ減らない(攻めている証)。
    var heartLossAligned: Int = 0

    // MARK: フェーズ進行
    /// 現フェーズの phaseProgress がこの値に達するとフェーズが進む。
    /// 1 = 各フェーズは「正しい手を 1 つ見抜けば AI が論点をずらして次フェーズへ」という
    /// 一手詰めパズル。同じ手の連投で進めようとすると減衰で躱されるため、フェーズごとに
    /// 異なる正解手を探させる(作業ゲー化防止 / 要件 §3.2.1)。
    var phaseAdvanceThreshold: Int = 1
    /// 急所命中は phaseProgress をこれだけ進める(一撃で進みやすい)。
    var weakpointProgress: Int = 2
    /// 通常の噛み合う手の phaseProgress 加算。
    var alignedProgress: Int = 1

    // MARK: 連投減衰(作業ゲー化防止 / 要件 §3.2.1)
    /// 直近何手分のカテゴリを減衰判定の対象にするか。
    var recentWindow: Int = 4
    /// 同一カテゴリが連続するごとに効果に掛かる係数(累乗)。0.55 → 2 連投で 0.30 倍。
    var repeatDecayFactor: Double = 0.55
    /// まったく同じサジェスト(同 id)を繰り返したときの追加係数。
    var sameSuggestionDecay: Double = 0.4
    /// 減衰がこの係数以下になった手は「躱される(.repeated)」扱いにする。
    var repeatedThreshold: Double = 0.35

    // MARK: 提示するサジェスト数
    var suggestionsPerTurn: Int = 4
    var minSuggestionsPerTurn: Int = 3

    // MARK: L3(自由入力 / 強気カード)— コアループ版では未使用だが回数だけ予約
    var freeInputChargesPerPlay: Int = 3

    static let `default` = GameConfig()
}
