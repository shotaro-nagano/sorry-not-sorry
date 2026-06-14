import SwiftUI

/// S7 設定 (画面設計 §S7)。
/// BGM / 効果音 / ハプティクスのトグル、利用規約・プライバシー・ATT 再設定への導線(プレースホルダ)、
/// データ削除(確認アラート後 appState.deleteAllData())、バージョン表記。戻る → router.goHome()。
/// iOS の設定画面らしく List(insetGrouped) で構成する。
struct SettingsView: View {

    @ObservedObject private var appState: AppState
    @ObservedObject private var router: AppRouter

    @State private var showDeleteConfirm = false

    private let appVersion = "v0.1.0"

    init(appState: AppState, router: AppRouter) {
        self.appState = appState
        self.router = router
    }

    var body: some View {
        ZStack {
            Theme.Color.bg
                .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                settingsList
            }
        }
        .alert("データを削除しますか?", isPresented: $showDeleteConfirm) {
            Button("削除する", role: .destructive) {
                appState.deleteAllData()
            }
            Button("取り消す", role: .cancel) {}
        } message: {
            Text("認定称号と断末魔コレクション、各種設定が初期化されます。この操作は取り消せません。")
        }
    }

    // MARK: ヘッダー
    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: { router.goHome() }) {
                Image(systemName: "chevron.left")
                    .font(Theme.Font.body(17, weight: .semibold))
                    .foregroundStyle(Theme.Color.onBrand)
                    .padding(Theme.Spacing.sm)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("戻る")

            Text("設定")
                .font(Theme.Font.body(18, weight: .bold))
                .foregroundStyle(Theme.Color.onBrand)

            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.sm)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Color.brand)
    }

    // MARK: 本体リスト
    private var settingsList: some View {
        List {
            // サウンド・触覚
            Section {
                toggleRow("BGM", systemImage: "music.note", isOn: $appState.bgmOn)
                toggleRow("効果音", systemImage: "speaker.wave.2", isOn: $appState.seOn)
                toggleRow("ハプティクス", systemImage: "hand.tap", isOn: $appState.hapticsOn)
            } header: {
                sectionHeader("サウンド・触覚")
            }

            // 規約・プライバシー
            Section {
                // ダミー導線。実 URL は本番フェーズで差し替え。
                // 利用規約: https://example.com/terms (ダミー)
                linkRow("利用規約", systemImage: "doc.plaintext")
                // プライバシーポリシー: https://example.com/privacy (ダミー)
                linkRow("プライバシーポリシー", systemImage: "lock.shield")
                // ATT 再設定: 設定アプリのトラッキング許可へ遷移予定 (ダミー)
                linkRow("トラッキング許可の再設定", systemImage: "hand.raised")
            } header: {
                sectionHeader("規約・プライバシー")
            } footer: {
                Text("各種ページは順次ご案内いたします。")
                    .font(Theme.Font.sub(12))
                    .foregroundStyle(Theme.Color.inkSub)
            }

            // データ管理
            Section {
                Button(role: .destructive) {
                    showDeleteConfirm = true
                } label: {
                    Label("データを削除", systemImage: "trash")
                        .font(Theme.Font.body(16))
                }
                .accessibilityLabel("データを削除")
            } header: {
                sectionHeader("データ管理")
            }

            // 情報
            Section {
                HStack {
                    Text("バージョン")
                        .font(Theme.Font.body(16))
                        .foregroundStyle(Theme.Color.ink)
                    Spacer()
                    Text(appVersion)
                        .font(Theme.Font.numeric(15, weight: .regular))
                        .foregroundStyle(Theme.Color.inkSub)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("バージョン \(appVersion)")

                HStack {
                    Text("運営")
                        .font(Theme.Font.body(16))
                        .foregroundStyle(Theme.Color.ink)
                    Spacer()
                    Text("GENERICORP サポートセンター")
                        .font(Theme.Font.sub(14))
                        .foregroundStyle(Theme.Color.inkSub)
                        .multilineTextAlignment(.trailing)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("運営 GENERICORP サポートセンター")
            } header: {
                sectionHeader("情報")
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Theme.Color.bg)
    }

    // MARK: 行ヘルパ
    private func toggleRow(_ title: String, systemImage: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Label {
                Text(title)
                    .font(Theme.Font.body(16))
                    .foregroundStyle(Theme.Color.ink)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(Theme.Color.brand)
            }
        }
        .tint(Theme.Color.brand)
        .accessibilityLabel(title)
    }

    private func linkRow(_ title: String, systemImage: String) -> some View {
        HStack {
            Label {
                Text(title)
                    .font(Theme.Font.body(16))
                    .foregroundStyle(Theme.Color.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(Theme.Color.brand)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(Theme.Font.sub(13, weight: .semibold))
                .foregroundStyle(Theme.Color.inkSub)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(Theme.Font.sub(13, weight: .semibold))
            .foregroundStyle(Theme.Color.inkSub)
    }
}
