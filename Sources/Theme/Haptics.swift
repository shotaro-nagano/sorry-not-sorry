import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// 手応えのハプティクス。噛み合い度に応じて強弱を変える (画面設計 §S3 手応えフィードバック)。
/// 設定でオフにできる。UIKit が無い環境では no-op。
enum Haptics {

    static func play(for engagement: Engagement, enabled: Bool) {
        guard enabled else { return }
        #if canImport(UIKit)
        switch engagement {
        case .weakpoint:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .aligned:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .glance:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .misaligned, .repeated:
            UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.4)
        case .backfire:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
        #endif
    }

    static func success(enabled: Bool) {
        guard enabled else { return }
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    static func warning(enabled: Bool) {
        guard enabled else { return }
        #if canImport(UIKit)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        #endif
    }
}
