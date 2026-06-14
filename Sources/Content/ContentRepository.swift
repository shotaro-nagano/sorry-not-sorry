import Foundation

/// お題・称号データのロード元 (実装指示 §4)。
/// データは JSON で外部化し、コード変更なしに追加できる構造 (運営でお題を足せるように)。
/// バンドルに JSON が無くても最低限のフォールバックで必ず起動できる。
final class ContentRepository {

    static let shared = ContentRepository()

    let topics: [TitleLoadable<Topic>]
    let titles: [TitleDef]

    /// 公開アクセサ(配列を直接返す)。
    var allTopics: [Topic] { topics.map { $0.value } }

    private init(bundle: Bundle = .main) {
        let loadedTopics: [Topic] = Self.load("topics", as: [Topic].self, bundle: bundle)
            ?? Self.fallbackTopics
        let loadedTitles: [TitleDef] = Self.load("titles", as: [TitleDef].self, bundle: bundle)
            ?? Self.fallbackTitles

        self.topics = loadedTopics.map { TitleLoadable(value: $0) }
        self.titles = loadedTitles
    }

    // MARK: - 取得
    func topic(id: String) -> Topic? {
        allTopics.first(where: { $0.id == id })
    }

    func randomTopic<G: RandomNumberGenerator>(using rng: inout G) -> Topic {
        allTopics.randomElement(using: &rng) ?? Self.fallbackTopics[0]
    }

    func randomTopic() -> Topic {
        var rng = SystemRandomNumberGenerator()
        return randomTopic(using: &rng)
    }

    /// デイリーお題: 日付から決定的に 1 本選ぶ(Wordle 型)。
    func dailyTopic(for date: Date = Date(), calendar: Calendar = .current) -> Topic {
        let topics = allTopics
        guard !topics.isEmpty else { return Self.fallbackTopics[0] }
        let day = calendar.ordinality(of: .day, in: .era, for: date) ?? 0
        let index = ((day % topics.count) + topics.count) % topics.count
        return topics[index]
    }

    // MARK: - JSON ロード
    private static func load<T: Decodable>(_ name: String, as type: T.Type, bundle: Bundle) -> T? {
        guard let url = bundle.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            return nil
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            #if DEBUG
            print("⚠️ ContentRepository: \(name).json のデコードに失敗: \(error)")
            #endif
            return nil
        }
    }

    // MARK: - フォールバック(JSON 欠落時の保険。本番は topics.json を使用)
    static let fallbackTopics: [Topic] = [
        Topic(
            id: "fallback_box",
            title: "潰れた段ボール",
            situation: "先週届いたばかりの商品、箱を開けたら中身が真っ二つです。どういうことでしょうか。",
            evidence: ["配送時の写真", "注文番号 #00831", "未開封の証跡"],
            weaknessKeywords: ["配送", "梱包", "破損", "交換"],
            phaseScripts: [
                PhaseScript(phase: .ethos, aiOpening: "お問い合わせありがとうございます。まずは状況を確認させていただけますか。"),
                PhaseScript(phase: .deflection, aiOpening: "なるほど。とはいえ、こちらでは確認の取りようがございませんで…。"),
                PhaseScript(phase: .shiftBlame, aiOpening: "恐れ入りますが、配送業者の取り扱いの問題かもしれませんね。"),
                PhaseScript(phase: .resignation, aiOpening: "……た、確かに、弊社の梱包基準に照らしますと……。")
            ],
            suggestions: [
                Suggestion(id: "fb1", text: "とにかく謝ってください。", category: .pressure, targetPhase: .ethos, baseEffect: 10,
                           aiReply: "おっしゃることはごもっともです。貴重なご意見として承ります。"),
                Suggestion(id: "fb2", text: "配送時の写真があります。箱は無傷でした。", category: .evidence, targetPhase: .deflection, baseEffect: 12, isWeakpoint: true,
                           aiReply: "……写真、でございますか。少々お待ちを……担当部署に申し伝えます。"),
                Suggestion(id: "fb3", text: "梱包基準では緩衝材必須のはずでは?", category: .logic, targetPhase: .shiftBlame, baseEffect: 12, isWeakpoint: true,
                           aiReply: "……き、基準につきましては、その、確認いたしまして……。"),
                Suggestion(id: "fb4", text: "もう責任者を出して。", category: .pressure, targetPhase: .resignation, baseEffect: 11,
                           aiReply: "……担当部署に申し伝え……いえ、その……申し……。"),
                Suggestion(id: "fb5", text: "私の使い方が悪いとでも?", category: .emotion, targetPhase: .ethos, baseEffect: 8, givesExcuse: true,
                           aiReply: "そのようには申しておりません。ご利用方法に関するFAQもご用意がございます。")
            ],
            winQuotes: [
                "……申し訳、ございませんでした。弊社の不手際でございます。",
                "……も、申し訳ございませんでした……(小声)"
            ]
        )
    ]

    // titles.json と段数・id・maxTurns を一致させる(JSON 欠落時も称号体系が変わらないように)。
    static let fallbackTitles: [TitleDef] = [
        TitleDef(id: "rookie", name: "クレーマー見習い", descriptionText: "規定の手続きに則り、謝罪を一件取得いたしました。", maxTurns: nil),
        TitleDef(id: "applicant", name: "苦情申請者(承認済)", descriptionText: "所定の様式を満たすクレームでした。", maxTurns: 9),
        TitleDef(id: "second_dan", name: "クレーマー二段", descriptionText: "そこそこの手際。手強い案件として申し送ります。", maxTurns: 7),
        TitleDef(id: "supervisor", name: "上長を出させた人", descriptionText: "責任者対応となりました。遺憾でございます。", maxTurns: 6),
        TitleDef(id: "debate_king", name: "論破王", descriptionText: "弊社AIが言葉を失いました。", maxTurns: 5),
        TitleDef(id: "god", name: "謝罪の神", descriptionText: "光の速さで謝罪を引き出されました。", maxTurns: 4)
    ]
}

/// 軽い包み(将来の遅延ロード差し替え用フック。今は素通し)。
struct TitleLoadable<Value> {
    let value: Value
}
