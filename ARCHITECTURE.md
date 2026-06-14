# ARCHITECTURE — SORRY, NOT SORRY (コアループ / L1台本・APIなし)

このドキュメントは実装の「契約」。新しいファイルを書くときは、ここで定義された
型・初期化シグネチャ・JSON スキーマ・デザイントークンに**厳密に**従うこと。
(対象: iOS / SwiftUI / iOS 16+ / iPhone 縦持ち。この段階は L1 台本のみ、API・課金・広告なし)

仕様の出典: `01_要件定義書` / `02_画面設計書` / `03_開発実装指示書` / `04_テスト仕様書`。

---

## 1. ディレクトリ構成

```
Sources/
  App/        SorryNotSorryApp(@main), RootView(ルーター), AppRouter, Route
  Theme/      DesignTokens(Theme.*), Haptics, Components/*
  Models/     GameModels.swift（全ドメイン型）
  Engine/     GameConfig, GameEngine（純粋ロジック）
  Content/    ContentRepository（JSON ロード）
  ViewModels/ AppState（永続化）, GameViewModel（S3 駆動）
  Views/      S0〜S7 の各画面（← ここを埋める）
Resources/    topics.json, titles.json, Assets.xcassets, Info.plist
Tests/        GameEngineTests など
```

「Sources/Engine」「Sources/Models」「Sources/Theme」「Sources/ViewModels」「Sources/App」は
**実装済み(spine)**。原則これらを編集せず、`Views/` と `Resources/` と `Tests/` を実装する。

---

## 2. 既存の型（spine。これらに合わせて書く）

### ドメイン (`Models/GameModels.swift`)
- `enum DebatePhase: String { ethos, deflection, shiftBlame, resignation }` — 論点フェーズ。`.label`, `.next`, `.order`。
- `enum CardCategory: String { evidence, logic, timeline, pressure, emotion }` — `.label`, `.symbolName`。
- `struct Suggestion { id, text, category, targetPhase, baseEffect, isWeakpoint, aiReply, givesExcuse }` — Codable。
- `struct PhaseScript { phase, aiOpening }`
- `struct Topic { id, title, situation, evidence:[String], weaknessKeywords:[String], phaseScripts:[PhaseScript], suggestions:[Suggestion], winQuotes:[String] }` — Codable。`.opening(for:)`。
- `struct TitleDef { id, name, descriptionText("description"), maxTurns:Int? }` — Codable。
- `struct MessageItem { id, sender(.ai/.user/.system), text }`
- `enum GameStatus { playing, won, lost(DefeatReason) }`, `enum DefeatReason { heartEmpty, turnLimit }`
- `struct GameState { topicId, currentPhase, phaseProgress, sorryGauge(0...100), heartGauge(0...100), turnCount, maxTurns, status, ... }`
- `enum Engagement { weakpoint, aligned, glance, misaligned, repeated, backfire }` — `.impact:Double`。
- `struct GameSummary { topicTitle, won, turns, clearSeconds, titleName, apologyLine:String?, defeatReason:DefeatReason? }`

### ロジック (`Engine/`)
- `GameEngine.resolve(state:chosen:topic:config:) -> TurnResult` — 1ターン解決(純粋)。
- `GameEngine.presentation(state:topic:config:[using:]) -> [Suggestion]` — 提示する手の選定。
- `GameEngine.makeInitialState(topic:config:)`、`GameEngine.awardedTitle(turns:titles:)`。
- `GameConfig`（調整値。`.default`）。

### 状態 (`ViewModels/`)
- `@MainActor AppState: ObservableObject` — `bgmOn/seOn/hapticsOn`, `unlockedTitleIds`, `collectedApologies`,
  `unlockTitle(_:)`, `collectApology(_:)`, `isDailyCleared(for:)`, `deleteAllData()`。
- `@MainActor GameViewModel: ObservableObject` — `state, messages:[MessageItem], suggestions:[Suggestion],
  isAITyping, lastEngagement, freeInputCharges, sorryProgress, heartProgress, isFinished`,
  `start()`, `select(_:) async`。決着は `onEnd` 経由で Router が処理(画面側で呼ぶ必要なし)。

### ナビゲーション (`App/`)
- `@MainActor AppRouter: ObservableObject` — `route`, `activeGame`, `content`, `appState`,
  `finishSplash()`, `goHome()`, `startRandom()`, `startDaily()`, `beginChat(_:isDaily:)`,
  `presentTopic(_:isDaily:)`, `showCollection()`, `showSettings()`, `nextTopic()`。
- 画面は `@EnvironmentObject` ではなく **init で router/appState を受け取る**(下記 §3 の契約どおり)。

### デザイン (`Theme/`)
- 色: `Theme.Color.{bg,surface,aiBubble,userBubble,ink,inkSub,line,brand,gaugeSorry,gaugeTemper,success,onBrand}`
- 文字: `Theme.Font.{chatBody,title,button,sub(_:),body(_:),numeric(_:)}`
- 余白: `Theme.Spacing.{xs,sm,md,lg,xl,xxl,screenH}` / 角丸: `Theme.Radius.{bubble,button,card,chip}`
- 影: `Theme.Shadow.*` / モーション: `Theme.Motion.gauge(reduceMotion:)`
- 部品: `ChatBubble(message:)`, `GaugeBar(title:progress:tint:showsPercent:showsTitle:)`,
  `SuggestionChipRow(suggestions:isEnabled:onSelect:)`, `PrimaryButton(title:style:systemImage:action:)`,
  `TypingIndicator(agentName:)`, `Haptics.play(for:enabled:)`。

---

## 3. 画面の init 契約（`Views/` で実装。RootView がこの形で生成する）

`RootView.swift` は以下の **正確な** イニシャライザで各画面を生成する。型名・引数を一致させること。

| 画面 | struct と init | 役割 / 呼ぶ Router メソッド |
| --- | --- | --- |
| S0 | `SplashView(onFinish: @escaping () -> Void)` | 1.5秒で `onFinish()`。架空企業ロゴ。 |
| S1 | `HomeView(router: AppRouter, appState: AppState)` | 「お問い合わせを始める」→`router.startRandom()`／デイリー→`router.startDaily()`／コレクション→`router.showCollection()`／設定→`router.showSettings()` |
| S2 | `TopicView(topic: Topic, isDaily: Bool, router: AppRouter)` | ご用件提示。「お問い合わせる」→`router.beginChat(topic, isDaily: isDaily)`／戻る→`router.goHome()` |
| S3 | `ChatView(viewModel: GameViewModel, router: AppRouter)` | 本体。`viewModel.suggestions` を `SuggestionChipRow` で出し、選択で `Task { await viewModel.select($0) }`。決着は VM→Router が自動遷移。戻る→`router.goHome()` |
| S4 | `WinView(summary: GameSummary, router: AppRouter)` | 勝利演出＋結果＋シェア。次の条件→`router.nextTopic()`／ホーム→`router.goHome()` |
| S5 | `LoseView(summary: GameSummary, router: AppRouter)` | 電話回し演出。もう一度→`router.nextTopic()`／ホーム→`router.goHome()` |
| S6 | `CollectionView(appState: AppState, titles: [TitleDef], router: AppRouter)` | 称号一覧(未獲得はグレー)＋集めた謝罪セリフ。戻る→`router.goHome()` |
| S7 | `SettingsView(appState: AppState, router: AppRouter)` | BGM/SE/ハプティクス トグル、利用規約/プライバシー/ATT 導線(プレースホルダ可)、データ削除→`appState.deleteAllData()`。戻る→`router.goHome()` |

各画面の最上位は背景 `Theme.Color.bg` を敷き、セーフエリアを尊重する。`router`/`appState` は
`@ObservedObject` として保持すること(例: `init` で受けて `@ObservedObject private var router`)。

### S3 ChatView の要点（最重要）
- 上部ヘッダー: 架空企業名「GENERICORP サポート」/「サポート担当 AI-7号」/ 謝罪ゲージ(常時)。
  `GaugeBar(title:"謝罪まで", progress: viewModel.sorryProgress, tint: Theme.Color.gaugeSorry)`。
- メッセージリスト: `ScrollViewReader` + `viewModel.messages` を `ChatBubble`。新着で自動スクロール。
- `viewModel.isAITyping` のとき末尾に `TypingIndicator()`。
- 下部: 心臓ゲージ `GaugeBar(title:"心臓", progress: viewModel.heartProgress, tint: Theme.Color.gaugeTemper, showsPercent:false)`、
  その下に `SuggestionChipRow(suggestions: viewModel.suggestions, isEnabled: !viewModel.isAITyping && !viewModel.isFinished, onSelect: { s in Task { await viewModel.select(s) } })`。
- 強気カード(L3 自由入力)ボタンは **表示するが無効** にし、注記「AI連携はフェーズ3(本コアループ版は未実装)」。`viewModel.freeInputCharges` を「残N」として表示してよい。
- 手応え: `.onChange(of: viewModel.lastEngagement)` で `Haptics.play(for:enabled: appState.hapticsOn)`。
  ※ ChatView は `appState` も持たないので、ハプティクス可否は `router.appState.hapticsOn` を参照(router 経由)。
- **絶対禁止**: サジェストに噛み合い度・効果量・急所マーク・対応フェーズを表示しないこと。

---

## 4. コンテンツ JSON スキーマ

### `Resources/topics.json`  （`[Topic]` の配列。10〜15 本）
```json
[
  {
    "id": "subscription_cancel",
    "title": "解約したのに課金",
    "situation": "先月サブスクを解約したはずなのに、今月もしっかり課金されています。どういうことですか?",
    "evidence": ["解約完了メール 4/2 受信", "クレカ明細 5/1 課金", "解約画面のスクショ"],
    "weaknessKeywords": ["解約", "課金", "返金", "完了メール", "日付"],
    "phaseScripts": [
      { "phase": "ethos",       "aiOpening": "お問い合わせありがとうございます。まずは状況を確認させていただけますか。" },
      { "phase": "deflection",  "aiOpening": "なるほど。とはいえ、課金には様々な事情がございまして…。" },
      { "phase": "shiftBlame",  "aiOpening": "恐れ入りますが、解約手続きが正しく完了されていなかった可能性が…。" },
      { "phase": "resignation", "aiOpening": "……た、確かに、こちらの記録を拝見しますと……。" }
    ],
    "suggestions": [
      { "id": "sc_e1", "text": "とにかく一言、謝ってください。", "category": "pressure", "targetPhase": "ethos", "baseEffect": 10, "isWeakpoint": false, "aiReply": "貴重なご意見として承ります。" },
      { "id": "sc_d1", "text": "解約完了メール、4月2日に届いてます。", "category": "evidence", "targetPhase": "deflection", "baseEffect": 12, "isWeakpoint": true, "aiReply": "……完了メール、でございますか。少々お待ちを……。" },
      { "id": "sc_b1", "text": "“正しく完了”の定義は? 完了画面も出ました。", "category": "logic", "targetPhase": "shiftBlame", "baseEffect": 12, "isWeakpoint": true, "aiReply": "……て、定義につきましては、その……確認いたします。" },
      { "id": "sc_r1", "text": "つまり二重課金、認めますね?", "category": "pressure", "targetPhase": "resignation", "baseEffect": 11, "isWeakpoint": false, "aiReply": "……申し……いえ、その……はい……。" },
      { "id": "sc_x1", "text": "あなた個人が悪いって言ってるの!", "category": "emotion", "targetPhase": "ethos", "baseEffect": 8, "isWeakpoint": false, "givesExcuse": true, "aiReply": "そのようには受け取っておりません。なお暴言にはお答えしかねます。" }
    ],
    "winQuotes": [
      "……申し訳ございませんでした。二重に課金しておりました。直ちに返金いたします。",
      "……も、申し訳、ございませんでした……(声が震えている)"
    ]
  }
]
```

スキーマ規則:
- `phase`/`targetPhase` は必ず `ethos | deflection | shiftBlame | resignation` のいずれか。
- `category` は `evidence | logic | timeline | pressure | emotion` のいずれか。
- `baseEffect` は 6〜14(10 = 標準。弱点手は 11〜13 推奨)。
- 各お題に `phaseScripts` 4 フェーズ全てを定義。各フェーズに **targetPhase が一致する手を最低 1 つ**含める
  (フェーズを進めるには現フェーズに噛み合う手が必要なため。無いと詰む)。
- `resignation` フェーズに噛み合う手を 1〜2 個用意(これがトドメ=謝罪を引き出す手)。
- `givesExcuse:true` の手を 1 個(感情的な悪手。心臓を大きく削る=罠)。
- `winQuotes` は 2〜3 個(毎回少し違う=魔窟コレクション)。事務的に崩れ落ちるトーン。
- `id` は全お題でユニーク(衝突回避のためお題ごとに接頭辞)。

### `Resources/titles.json`  （`[TitleDef]` の配列）
```json
[
  { "id": "rookie",     "name": "クレーマー見習い", "description": "とりあえず勝った。",          "maxTurns": null },
  { "id": "second_dan", "name": "クレーマー二段",   "description": "そこそこの手際。",            "maxTurns": 9 },
  { "id": "debate_king","name": "論破王",           "description": "AIが言葉を失った。",          "maxTurns": 6 },
  { "id": "god",        "name": "謝罪の神",         "description": "光の速さで謝罪を引き出した。", "maxTurns": 4 }
]
```
`maxTurns` が小さいほど上位称号。`null` は無条件(最低称号)。

---

## 5. 世界観・品質のルール（全画面・エラーコピーまで貫く）
- トーン: 「まじめに不気味な企業サポート」。慇懃無礼・事務的・絶対に謝らない世界。
- エラーや待機コピーも事務的トーンで(例: 通信エラー「ただ今、回線が混み合っております」)。
- ゲームっぽい派手な装飾・絵文字の多用・クリーム背景・セリフ体・ランダムタッチは禁止(AI生成臭の回避)。
- 称号やボタン文言も "お役所/コールセンター" 語彙。
- 文字は Dynamic Type で折れても崩れない。VoiceOver ラベルを付ける。横画面は縦固定。

---

## 6. やってはいけないこと
- spine（Engine/Models/Theme/ViewModels/App）の API を勝手に変えない。必要なら理由を添えて申告。
- サジェストに攻略情報(噛み合い/効果量/急所)を露出しない。
- API キーや外部通信を入れない(このフェーズは L1 のみ)。
- 実在の企業名・人物名・ブランド名を出さない(架空の GENERICORP のみ)。
