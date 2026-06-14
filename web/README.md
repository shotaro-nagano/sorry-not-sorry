# Web版プロトタイプ（ブラウザで遊べる）

Windows でも**ブラウザで実際にプレイ**して、コアループの手触り・面白さ
（仕様書フェーズ2の GO/NO-GO ゲート）を自分で確かめるための版です。

> ⚠️ これは検証用プロト。**本命は SwiftUI の iOS アプリ**（リポジトリ直下）です。
> ただし **お題・ゲームロジック・調整値・色は iOS 版と一致**させているので、
> ここで感じた面白さ／バランスはそのまま iOS 版に転写されます。

## 遊び方

`web/index.html` を**ダブルクリック**してブラウザで開くだけ。インストール不要・サーバー不要。

- お問い合わせを始める → ご用件確認 → AI-7号と交渉
- サジェスト（返答候補）を選んで、**現在の論点に噛み合う手**を見抜く
- 噛み合えば謝罪ゲージが伸び、AI は論点をずらして次フェーズへ（エートス→要点ずらし→責任転嫁→観念）
- ズレた手・同じ手の連投は躱され、心臓ゲージが削られる
- 謝罪ゲージ満タンで勝利（AIが陥落）／心臓ゼロ or ターン超過で敗北（電話回し）

スマホ実機で開けば `navigator.vibrate` で簡易ハプティクスも動きます。

## お題を増やした／バランスを調整したら

お題は `../Resources/topics.json`、称号は `../Resources/titles.json` が**単一の真実**。
編集後にこれを実行すると Web 版へ反映されます（`content.js` を再生成）:

```sh
node web/build.js
```

ゲームの調整値（ゲージ増減・連投減衰・ターン上限など）は、iOS 版は
`../Sources/Engine/GameConfig.swift`、Web 版は `index.html` 冒頭の `CFG` にあります
（両者の数値を一致させてあります。本格調整は GameConfig 側を正とし、Web へ手で同期）。

## 広告の有効化（実設定ポイント）

`index.html` 冒頭の `AD_CONFIG` に ID を入れるだけで切り替わります。

- **Web 配信（実ブラウザで本物のバナーを出す）**: Google AdSense を使用。
  `AD_CONFIG.provider = "adsense"`、`adsenseClient = "ca-pub-..."`、`adsenseSlot = "..."` を設定。
  起動時に AdSense スクリプトを自動注入し、各バナー枠が実広告 `<ins class="adsbygoogle">` になります。
  （※AdSense はアカウント審査・実ドメイン配信が必要。`file://` やローカルでは表示されません）
- **iOS アプリ**: AdMob を使用。`admobBannerId / admobInterstitialId / admobRewardedId` に本番 Unit ID を設定し、
  ネイティブ側（SwiftUI）で読み込みます（現状は Google 提供のテスト ID が入っています）。
- インタースティシャルの頻度は `AD_CONFIG.interstitialEvery`（既定 2＝2プレイに1回）。
- 広告枠の配置: ホーム / 案件選択 / お題 / ランキング / 着せ替え / 勝利 / 敗北（バナー）＋
  プレイ間（インタースティシャル）＋ 敗北画面（リワード動画でコンティニュー）。

> ATT（トラッキング許可）対応は iOS の `Info.plist`（`NSUserTrackingUsageDescription`）に実装済み。

## ファイル

- `index.html` — プレイ画面＋エンジン（`GameEngine.swift` の純粋ロジックを移植）＋ `AD_CONFIG`
- `content.js` — `Resources/*.json` から自動生成（手で編集しない）
- `build.js` — `content.js` の再生成スクリプト
- `i18n.js` — 多言語UI文字列
