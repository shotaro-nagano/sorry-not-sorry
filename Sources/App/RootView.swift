import SwiftUI

/// 画面遷移のルート。Router の現在 route に応じて画面を切り替える。
/// 各画面の init シグネチャはここで確定する「契約」(ARCHITECTURE.md 参照)。
struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        ZStack {
            Theme.Color.bg.ignoresSafeArea()
            content
                .transition(.opacity)
        }
        .animation(.easeInOut(duration: 0.25), value: routeKey)
    }

    @ViewBuilder
    private var content: some View {
        switch router.route {
        case .splash:
            SplashView(onFinish: { router.finishSplash() })

        case .home:
            HomeView(router: router, appState: appState)

        case let .topic(topic, isDaily):
            TopicView(topic: topic, isDaily: isDaily, router: router)

        case .chat:
            if let vm = router.activeGame {
                ChatView(viewModel: vm, router: router)
            } else {
                // 防御的フォールバック(通常起きない)。
                HomeView(router: router, appState: appState)
            }

        case let .win(summary):
            WinView(summary: summary, router: router)

        case let .lose(summary):
            LoseView(summary: summary, router: router)

        case .collection:
            CollectionView(appState: appState, titles: router.content.titles, router: router)

        case .settings:
            SettingsView(appState: appState, router: router)
        }
    }

    /// transition のトリガ用に route を粗いキーへ変換。
    private var routeKey: Int {
        switch router.route {
        case .splash: return 0
        case .home: return 1
        case .topic: return 2
        case .chat: return 3
        case .win: return 4
        case .lose: return 5
        case .collection: return 6
        case .settings: return 7
        }
    }
}
