import Foundation

/// 麻雀牌のデザイン
enum TileDesign: String, CaseIterable, Identifiable, Sendable {
    case realistic  // 実物と同じ並びの絵柄
    case penguin    // ペンギン付きの絵柄
    case number     // 数字と種類だけ

    var id: String { rawValue }

    var name: String {
        switch self {
        case .realistic: "本物風"
        case .penguin: "ペンギン"
        case .number: "数字"
        }
    }
}
