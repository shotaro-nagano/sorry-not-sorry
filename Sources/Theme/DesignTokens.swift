import SwiftUI

/// デザイントークン (画面設計 §0.3 準拠)。
/// 「まじめに不気味なサポート画面」= 無機質で事務的。色・角丸・タイポを 1 箇所に集約。
enum Theme {

    // MARK: - カラー
    enum Color {
        static let bg          = SwiftUI.Color(hex: 0xECEFF3) // サポート画面の無機質な薄灰
        static let surface     = SwiftUI.Color(hex: 0xFFFFFF) // 吹き出し・カード
        static let aiBubble    = SwiftUI.Color(hex: 0xFFFFFF) // AI(白・細グレー枠)
        static let userBubble  = SwiftUI.Color(hex: 0x2B7FFF) // ユーザー(事務的な青)
        static let ink         = SwiftUI.Color(hex: 0x1C1F24) // 主テキスト
        static let inkSub      = SwiftUI.Color(hex: 0x6B7280) // 補助テキスト・タイムスタンプ
        static let line        = SwiftUI.Color(hex: 0xD5DAE1) // 区切り線・枠
        static let brand       = SwiftUI.Color(hex: 0x1A3A5C) // 架空企業のコーポレート紺(ヘッダー)
        static let gaugeSorry  = SwiftUI.Color(hex: 0xE8A13A) // 謝罪ゲージ(満ちると祝祭)
        static let gaugeTemper = SwiftUI.Color(hex: 0xD7483B) // 心臓ゲージ(減ると焦る赤)
        static let success     = SwiftUI.Color(hex: 0x2FA36B) // 勝利アクセント
        static let onBrand     = SwiftUI.Color.white
    }

    // MARK: - タイポグラフィ (SF Pro / 数値のみ Rounded)
    enum Font {
        static func body(_ size: CGFloat = 17, weight: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .default)
        }
        static func sub(_ size: CGFloat = 13, weight: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .default)
        }
        /// ゲージ数値など強調する数字のみ Rounded。
        static func numeric(_ size: CGFloat, weight: SwiftUI.Font.Weight = .semibold) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .rounded)
        }
        static let chatBody  = body(17)
        static let timestamp = sub(11)
        static let title     = body(22, weight: .bold)
        static let button    = body(17, weight: .semibold)
    }

    // MARK: - 余白
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let screenH: CGFloat = 20   // 画面左右余白
    }

    // MARK: - 角丸
    enum Radius {
        static let bubble: CGFloat = 18
        static let button: CGFloat = 12
        static let card:   CGFloat = 16
        static let chip:   CGFloat = 14
    }

    // MARK: - 影 (ごく薄く。事務的なフラットさを保つ)
    enum Shadow {
        static let color = SwiftUI.Color.black.opacity(0.06)
        static let radius: CGFloat = 4
        static let y: CGFloat = 2
    }

    // MARK: - レイアウト定数 (アイコン点サイズ・最大幅などのマジックナンバー集約)
    enum Layout {
        static let iconSM: CGFloat = 40
        static let iconMD: CGFloat = 44
        static let iconLG: CGFloat = 56
        /// iPad 等の広い画面でコンテンツが間延びしない上限幅。
        static let contentMaxWidth: CGFloat = 520
        /// サジェストトレイがこれを超えたら内部スクロール(小型端末/特大文字での詰まり防止)。
        static let suggestionTrayMaxHeight: CGFloat = 320
    }

    // MARK: - アニメーション
    enum Motion {
        static let gauge   = Animation.easeOut(duration: 0.45)
        static let bubble  = Animation.spring(response: 0.35, dampingFraction: 0.8)
        /// Reduce Motion 時に演出を簡略化するためのフラグ参照用。
        static func gauge(reduceMotion: Bool) -> Animation {
            reduceMotion ? .easeOut(duration: 0.01) : gauge
        }
    }
}

// MARK: - Color(hex:) ヘルパ
extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}
