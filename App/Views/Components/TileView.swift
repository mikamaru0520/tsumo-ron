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
                HStack(spacing: 8) {
                    tileRow(meld.tiles, startIndex: example.melds[..<index].reduce(0) { $0 + $1.tiles.count })

                    if meld.isCalled {
                        Text("ポン")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appTextSecondary)
                    }
                }
            }

            if example.melds.isEmpty {
                // 七対子の場合
                FlowLayout(spacing: 8) {
                    ForEach(Array(stride(from: 0, to: example.pair.count, by: 2)), id: \.self) { start in
                        tileRow(Array(example.pair[start..<min(start + 2, example.pair.count)]), startIndex: start)
                    }
                }
            } else {
                // 通常の雀頭
                tileRow(example.pair, startIndex: example.melds.reduce(0) { $0 + $1.tiles.count })
            }
        }
    }

    /// 牌を横に並べる。startIndex は先頭の牌が牌姿全体の何番目か
    private func tileRow(_ tiles: [Tile], startIndex: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(Array(tiles.enumerated()), id: \.offset) { offset, tile in
                TileView(tile, design: design, isWinning: startIndex + offset == example.winningTileIndex)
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
