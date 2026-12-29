import SwiftUI
import TsumoRonCore

struct TileView: View {
    let tile: Tile
    let design: TileDesign
    let isWinning: Bool

    init(_ tile: Tile, design: TileDesign = .realistic, isWinning: Bool = false) {
        self.tile = tile
        self.design = design
        self.isWinning = isWinning
    }

    var body: some View {
        ZStack {
            // 背景（アイボリー）
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 0.98, green: 0.96, blue: 0.93))
                .shadow(color: .black.opacity(0.15), radius: 3, x: 0, y: 2)

            // 和了牌のハイライト
            if isWinning {
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Color.appAccentYellow, lineWidth: 3)
            }

            // 牌の内容
            switch design {
            case .realistic:
                RealisticTileFace(tile: tile)
            case .penguin:
                PenguinTileFace(tile: tile)
            case .number:
                NumberTileFace(tile: tile)
            }
        }
        .frame(width: 40, height: 56)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenName)
    }

    /// 読み上げ用の牌の名前（白は絵柄がないため必要）
    private var spokenName: String {
        if let number = tile.displayNumber, let suit = tile.displaySuit {
            return number + suit
        }
        return tile.displayJihai ?? "白"
    }
}

/// 牌姿を表示するビュー
struct HandView: View {
    let example: YakuExample
    var design: TileDesign = .realistic

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 面子ごとに表示
            ForEach(Array(example.melds.enumerated()), id: \.offset) { index, meld in
                HStack(spacing: 2) {
                    ForEach(Array(meld.tiles.enumerated()), id: \.offset) { tileIndex, tile in
                        TileView(
                            tile,
                            design: design,
                            isWinning: tile == example.winningTile
                        )
                    }
                }
            }

            // 雀頭
            if !example.pair.isEmpty && example.melds.isEmpty {
                // 七対子の場合
                let pairs = stride(from: 0, to: example.pair.count, by: 2).map {
                    Array(example.pair[$0..<min($0+2, example.pair.count)])
                }
                FlowLayout(spacing: 8) {
                    ForEach(Array(pairs.enumerated()), id: \.offset) { pairIndex, pair in
                        HStack(spacing: 2) {
                            ForEach(Array(pair.enumerated()), id: \.offset) { tileIndex, tile in
                                TileView(
                                    tile,
                                    design: design,
                                    isWinning: tile == example.winningTile
                                )
                            }
                        }
                    }
                }
            } else {
                // 通常の雀頭
                HStack(spacing: 2) {
                    ForEach(Array(example.pair.enumerated()), id: \.offset) { index, tile in
                        TileView(
                            tile,
                            design: design,
                            isWinning: tile == example.winningTile
                        )
                    }
                }
            }
        }
    }
}

/// 自動折り返しレイアウト
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    // 改行
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                x += size.width + spacing
                lineHeight = max(lineHeight, size.height)
            }

            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

#Preview("デザインの比較") {
    VStack(spacing: 16) {
        ForEach(TileDesign.allCases) { design in
            HStack(spacing: 2) {
                TileView(.manzu(5), design: design)
                TileView(.pinzu(7), design: design)
                TileView(.souzu(1), design: design)
                TileView(.souzu(9), design: design)
                TileView(.jihai(.ton), design: design)
                TileView(.jihai(.haku), design: design)
                TileView(.jihai(.hatsu), design: design, isWinning: true)
            }
        }
    }
}
