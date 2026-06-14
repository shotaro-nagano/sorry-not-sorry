import SwiftUI

@main
struct SorryNotSorryApp: App {
    @StateObject private var appState: AppState
    @StateObject private var router: AppRouter

    init() {
        let state = AppState()
        _appState = StateObject(wrappedValue: state)
        _router = StateObject(wrappedValue: AppRouter(appState: state))
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(router)
                // iPhone 縦持ち前提。iPad でも拡大表示で破綻させない (要件 §6)。
                .preferredColorScheme(nil)
        }
    }
}
