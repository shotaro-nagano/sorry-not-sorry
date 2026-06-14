import XCTest
@testable import SorryNotSorry

/// コンテンツ(お題・称号)ロード層の健全性を検証する。
/// バンドルに topics.json / titles.json が無い CI でも、ContentRepository は
/// フォールバックで必ず起動できる契約。よって「空でない/構造が満たされている」ことに
/// 焦点を当て、特定の JSON 本数には依存しない。
final class ContentRepositoryTests: XCTestCase {

    private var repo: ContentRepository { ContentRepository.shared }

    // MARK: - 基本: お題・称号が空でない

    func testAllTopicsNotEmpty() {
        XCTAssertFalse(repo.allTopics.isEmpty, "お題は最低 1 本必要(フォールバック含む)")
    }

    func testTitlesNotEmpty() {
        XCTAssertFalse(repo.titles.isEmpty, "称号は最低 1 件必要(フォールバック含む)")
    }

    // MARK: - 各お題が 4 フェーズを持ち、各フェーズに噛み合う手が最低 1 つある

    func testEachTopicCoversAllPhasesWithAlignedMove() {
        for topic in repo.allTopics {
            // 4 フェーズの口上がすべて定義されている(opening(for:) が引ける)。
            for phase in DebatePhase.allCases {
                XCTAssertNotNil(
                    topic.opening(for: phase),
                    "お題 '\(topic.id)' はフェーズ \(phase.rawValue) の口上を持つべき"
                )
            }

            // 各フェーズに targetPhase が一致する手を最低 1 つ含む(無いと詰む)。
            for phase in DebatePhase.allCases {
                let aligned = topic.suggestions.filter { $0.targetPhase == phase }
                XCTAssertFalse(
                    aligned.isEmpty,
                    "お題 '\(topic.id)' はフェーズ \(phase.rawValue) に噛み合う手を最低 1 つ持つべき"
                )
            }
        }
    }

    // MARK: - 勝利セリフが空でない

    func testEachTopicHasWinQuotes() {
        for topic in repo.allTopics {
            XCTAssertFalse(topic.winQuotes.isEmpty, "お題 '\(topic.id)' は勝利セリフを持つべき")
        }
    }

    // MARK: - suggestion id が全体でユニーク

    func testSuggestionIdsAreGloballyUnique() {
        let allIds = repo.allTopics.flatMap { $0.suggestions.map { $0.id } }
        let uniqueIds = Set(allIds)
        XCTAssertEqual(
            allIds.count, uniqueIds.count,
            "suggestion の id は全お題を通じてユニークであるべき(衝突: \(duplicates(allIds)))"
        )
    }

    // MARK: - topic id もユニーク

    func testTopicIdsAreUnique() {
        let ids = repo.allTopics.map { $0.id }
        XCTAssertEqual(ids.count, Set(ids).count, "お題 id はユニークであるべき(衝突: \(duplicates(ids)))")
    }

    // MARK: - 称号: name / id が空でなく、id がユニーク

    func testTitlesHaveNamesAndUniqueIds() {
        for title in repo.titles {
            XCTAssertFalse(title.id.isEmpty, "称号 id が空")
            XCTAssertFalse(title.name.isEmpty, "称号 '\(title.id)' の name が空")
        }
        let ids = repo.titles.map { $0.id }
        XCTAssertEqual(ids.count, Set(ids).count, "称号 id はユニークであるべき")

        // 無条件称号(maxTurns == nil)が最低 1 件は存在(必ず何かしら付与できる)。
        XCTAssertTrue(repo.titles.contains { $0.maxTurns == nil }, "無条件の最低称号が必要")
    }

    // MARK: - 補助

    private func duplicates(_ ids: [String]) -> [String] {
        var seen = Set<String>()
        var dups = Set<String>()
        for id in ids {
            if !seen.insert(id).inserted { dups.insert(id) }
        }
        return Array(dups).sorted()
    }
}
