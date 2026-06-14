# SORRY, NOT SORRY

AI サポートに「謝らせる」会話型クソゲー（iOS / SwiftUI / iPhone 縦持ち）。

架空企業 **GENERICORP** の慇懃無礼なサポート AI を、証拠と正論で論破し、
事務的に崩れ落ちる謝罪を引き出すゲームです。

> 世界観: 「まじめに不気味な企業サポート」。絶対に謝らない・事務的・慇懃無礼。

---

## このリポジトリの段階

**コアループ / L1 台本・API なし** の段階です。

- ゲームの中核（フェーズ進行・噛み合い判定・連投減衰・ゲージ・称号・コレクション）は実装済み。
- 会話はすべて **L1 = 事前定義の台本（`Resources/topics.json`）** で駆動します。
- **外部通信・API キー・課金・広告・サーバーは一切含みません。**
- L3（自由入力 AI 連携）はフェーズ 3 として未実装。UI 上はボタンを表示しますが **無効** です。

実在の企業名・人物名・ブランド名は登場しません（架空の GENERICORP のみ）。

---

## ビルド手順（Mac 前提）

> **Windows ではビルドできません。** Xcode（macOS 専用）が必須です。
> 本リポジトリの Windows 環境はエディタ／レビュー用途に限られます。

`*.xcodeproj` は [XcodeGen](https://github.com/yonaskolb/XcodeGen) による生成物のため、
リポジトリには含めません（`project.yml` が真実）。生成してから開きます。

```sh
# 1. XcodeGen を入れる（初回のみ）
brew install xcodegen

# 2. リポジトリルートでプロジェクトを生成
xcodegen generate

# 3. 生成された SorryNotSorry.xcodeproj を Xcode で開く
open SorryNotSorry.xcodeproj

# 4. 実機 / シミュレータ（iPhone・iOS 16+）を選んで Run（Cmd+R）
```

ファイルを追加・削除したら、再度 `xcodegen generate` を実行してプロジェクトを更新します
（pbxproj を手書きしないことで、ファイル追加時の競合・破損を避けています）。

### 主要ビルド設定（`project.yml`）

- Bundle ID: `com.generichq.sorrynotsorry`
- Deployment Target: iOS 16.0
- Marketing Version: 0.1.0 / Build: 1
- `INFOPLIST_FILE: Resources/Info.plist`（`GENERATE_INFOPLIST_FILE: NO`）
- 端末: iPhone / iPad（`TARGETED_DEVICE_FAMILY: 1,2`）、**縦固定**
- AppIcon: `AppIcon`（画像は要差し替え。下記「既知の制約」参照）

---

## テスト実行

```sh
# CLI（シミュレータを指定して実行）
xcodebuild test \
  -project SorryNotSorry.xcodeproj \
  -scheme SorryNotSorry \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

または Xcode で `SorryNotSorry` スキームを選び **Cmd+U**。

テストは `Tests/`（`GameEngineTests` など）に配置します。
ロジック（`Sources/Engine`）は純粋関数なので UI なしで検証できます。

---

## ディレクトリ構成の要約

詳細・型・初期化シグネチャ・JSON スキーマ・デザイントークンは
**[`ARCHITECTURE.md`](./ARCHITECTURE.md) が唯一の契約**です。新規実装前に必ず参照してください。

```
Sources/
  App/        SorryNotSorryApp(@main), RootView(ルーター), AppRouter
  Theme/      DesignTokens(Theme.*), Haptics, Components/*
  Models/     GameModels.swift（全ドメイン型）
  Engine/     GameConfig, GameEngine（純粋ロジック）
  Content/    ContentRepository（JSON ロード）
  ViewModels/ AppState（永続化）, GameViewModel（S3 駆動）
  Views/      S0〜S7 の各画面
Resources/    topics.json, titles.json, Assets.xcassets, Info.plist
Tests/        GameEngineTests など
```

`Sources/Engine` `Sources/Models` `Sources/Theme` `Sources/ViewModels` `Sources/App` は
**実装済み (spine)**。これらの API は変更しないでください。

---

## 既知の制約 / 未実装

- **L3 自由入力 AI**（強気カード）はフェーズ 3 として未実装。UI 上はボタンを表示するが **無効**。
- **シェア**は簡易実装（テキスト中心）。OGP 画像生成・専用カードは未対応。
- **広告 / 課金 / サーバー**は未統合（このフェーズは L1 台本のみ・外部通信なし）。
- **AppIcon 画像は要差し替え**。`Resources/Assets.xcassets/AppIcon.appiconset` は枠のみで、
  1024×1024 の実画像が未配置。提出前に差し替えること。
- **お題は 12 本**（`Resources/topics.json`）。今後の拡充を想定。
- AccentColor はブランド色 `#1A3A5C` を設定済み。

---

## 今後の人間側作業

- **Apple Developer Program** 登録（実機配布・TestFlight・App Store 提出に必須）。
- **広告（AdMob 等）** アカウント取得と SDK 統合（フェーズ判断後）。
- **Anthropic アカウント / API キー** 取得（L3 自由入力 AI 用。フェーズ 3）。
  - **API キーはアプリに同梱しないこと。** 必ずサーバー側で秘匿し、アプリは自前バックエンド経由で呼ぶ。
- **App Store 提出メタ**（スクリーンショット、説明文、プライバシー表示、年齢区分、
  ATT 用文言の最終確認 ＝ `Info.plist` の `NSUserTrackingUsageDescription`）。
- **利用規約 / プライバシーポリシー**の本文整備（設定画面の導線は現状プレースホルダ）。
