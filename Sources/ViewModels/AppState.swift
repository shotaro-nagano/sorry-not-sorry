import Foundation
import Combine

/// 永続化される横断状態: 設定・獲得称号・集めた謝罪セリフ(魔窟コレクション)。
/// UserDefaults をバックエンドにした素朴な実装(MVP コアループ用)。
@MainActor
final class AppState: ObservableObject {

    // MARK: 設定
    @Published var bgmOn: Bool { didSet { defaults.set(bgmOn, forKey: Keys.bgm) } }
    @Published var seOn: Bool { didSet { defaults.set(seOn, forKey: Keys.se) } }
    @Published var hapticsOn: Bool { didSet { defaults.set(hapticsOn, forKey: Keys.haptics) } }

    // MARK: コレクション
    @Published private(set) var unlockedTitleIds: Set<String>
    @Published private(set) var collectedApologies: [String]
    @Published private(set) var dailyClearedKey: String?   // "yyyy-MM-dd" 形式。デイリー達成日。

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.bgmOn = defaults.object(forKey: Keys.bgm) as? Bool ?? true
        self.seOn = defaults.object(forKey: Keys.se) as? Bool ?? true
        self.hapticsOn = defaults.object(forKey: Keys.haptics) as? Bool ?? true
        self.unlockedTitleIds = Set(defaults.stringArray(forKey: Keys.titles) ?? [])
        self.collectedApologies = defaults.stringArray(forKey: Keys.apologies) ?? []
        self.dailyClearedKey = defaults.string(forKey: Keys.daily)
    }

    // MARK: 記録
    func unlockTitle(_ id: String) {
        guard !unlockedTitleIds.contains(id) else { return }
        unlockedTitleIds.insert(id)
        defaults.set(Array(unlockedTitleIds), forKey: Keys.titles)
    }

    func collectApology(_ line: String) {
        guard !collectedApologies.contains(line) else { return }
        collectedApologies.append(line)
        defaults.set(collectedApologies, forKey: Keys.apologies)
    }

    func markDailyCleared(for date: Date = Date()) {
        let key = Self.dayKey(date)
        dailyClearedKey = key
        defaults.set(key, forKey: Keys.daily)
    }

    func isDailyCleared(for date: Date = Date()) -> Bool {
        dailyClearedKey == Self.dayKey(date)
    }

    // MARK: データ削除 (設定 §S7 / テスト 1.6)
    func deleteAllData() {
        unlockedTitleIds = []
        collectedApologies = []
        dailyClearedKey = nil
        for key in Keys.all { defaults.removeObject(forKey: key) }
        // 設定はデフォルトへ
        bgmOn = true; seOn = true; hapticsOn = true
    }

    // MARK: ヘルパ
    static func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private enum Keys {
        static let bgm = "settings.bgm"
        static let se = "settings.se"
        static let haptics = "settings.haptics"
        static let titles = "collection.titles"
        static let apologies = "collection.apologies"
        static let daily = "daily.clearedKey"
        static var all: [String] { [titles, apologies, daily] }
    }
}
