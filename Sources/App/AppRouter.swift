import Foundation
import Combine

/// 画面遷移の宛先 (画面設計 §4)。
enum Route {
    case splash
    case home
    case topic(Topic, isDaily: Bool)
    case chat
    case win(GameSummary)
    case lose(GameSummary)
    case collection
    case settings
}

/// アプリ全体のナビゲーションと 1 プレイのライフサイクルを統括する。
/// 画面(View)はこの Router のメソッドを呼ぶだけで遷移する(View は遷移ロジックを持たない)。
@MainActor
final class AppRouter: ObservableObject {

    @Published var route: Route = .splash
    /// 進行中の 1 プレイ。チャット画面が参照する。
    @Published private(set) var activeGame: GameViewModel?

    let appState: AppState
    let content: ContentRepository
    let config: GameConfig

    init(appState: AppState, content: ContentRepository = .shared, config: GameConfig = .default) {
        self.appState = appState
        self.content = content
        self.config = config
    }

    // MARK: 起動
    func finishSplash() { route = .home }

    func goHome() {
        activeGame = nil
        route = .home
    }

    // MARK: お題の提示
    func startRandom() {
        presentTopic(content.randomTopic(), isDaily: false)
    }

    func startDaily() {
        presentTopic(content.dailyTopic(), isDaily: true)
    }

    func presentTopic(_ topic: Topic, isDaily: Bool) {
        route = .topic(topic, isDaily: isDaily)
    }

    // MARK: チャット開始
    func beginChat(_ topic: Topic, isDaily: Bool) {
        let vm = GameViewModel(topic: topic, config: config, titles: content.titles)
        vm.onEnd = { [weak self] summary in
            self?.handleEnd(summary, isDaily: isDaily)
        }
        activeGame = vm
        route = .chat
        vm.start()
    }

    private func handleEnd(_ summary: GameSummary, isDaily: Bool) {
        if summary.won {
            if let id = activeGame?.awardedTitleId() {
                appState.unlockTitle(id)
            }
            if let line = summary.apologyLine {
                appState.collectApology(line)
            }
            if isDaily {
                appState.markDailyCleared()
            }
            route = .win(summary)
        } else {
            route = .lose(summary)
        }
    }

    // MARK: 周辺画面
    func showCollection() { route = .collection }
    func showSettings() { route = .settings }

    // MARK: 決着後
    func nextTopic() { startRandom() }
}
