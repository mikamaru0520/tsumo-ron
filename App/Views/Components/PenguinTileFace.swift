import SwiftUI
import TsumoRonCore

/// ペンギン付きの牌の絵柄
struct PenguinTileFace: View {
    let tile: Tile

    var body: some View {
        VStack(spacing: 0) {
            // 上部：数字や文字
            switch tile {
            case .manzu(let num):
                manzuContent(num)
            case .pinzu(let num):
                pinzuContent(num)
            case .souzu(let num):
                souzuContent(num)
            case .jihai(let type):
                jihaiContent(type)
            }

            Spacer(minLength: 0)

            // 下部：ペンギン
            penguinView()
                .padding(.bottom, 2)
        }
        .padding(.top, 4)
        .padding(.horizontal, 2)
    }

    // MARK: - 萬子
    @ViewBuilder
    private func manzuContent(_ num: Int) -> some View {
        VStack(spacing: 0) {
            Text(kanjiNumber(num))
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.4, green: 0.5, blue: 0.6))
            Text("萬")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 1.0, green: 0.4, blue: 0.4))
        }
    }

    // MARK: - 索子（縦棒）
    @ViewBuilder
    private func souzuContent(_ num: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<num, id: \.self) { index in
                Capsule()
                    .fill(Color(red: 0.3, green: 0.6, blue: 0.5))
                    .frame(width: 2, height: 12)
            }
        }
        .frame(height: 14)
    }

    // MARK: - 筒子（丸）
    @ViewBuilder
    private func pinzuContent(_ num: Int) -> some View {
        let rows = pinzuLayout(num)
        VStack(spacing: 2) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 2) {
                    ForEach(Array(row.enumerated()), id: \.offset) { index, _ in
                        Circle()
                            .strokeBorder(index % 2 == 0 ? Color(red: 0.5, green: 0.6, blue: 0.75) : Color(red: 1.0, green: 0.6, blue: 0.65), lineWidth: 1.5)
                            .frame(width: 6, height: 6)
                    }
                }
            }
        }
        .frame(height: 24)
    }

    private func pinzuLayout(_ num: Int) -> [[Int]] {
        switch num {
        case 1: return [[0]]
        case 2: return [[0], [0]]
        case 3: return [[0], [0], [0]]
        case 4: return [[0, 0], [0, 0]]
        case 5: return [[0, 0], [0], [0, 0]]
        case 6: return [[0, 0, 0], [0, 0, 0]]
        case 7: return [[0, 0], [0, 0, 0], [0, 0]]
        case 8: return [[0, 0, 0], [0, 0], [0, 0, 0]]
        case 9: return [[0, 0, 0], [0, 0, 0], [0, 0, 0]]
        default: return [[0]]
        }
    }

    // MARK: - 字牌
    @ViewBuilder
    private func jihaiContent(_ type: JihaiType) -> some View {
        switch type {
        case .ton:
            Text("東")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.4, green: 0.5, blue: 0.6))
        case .nan:
            Text("南")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.4, green: 0.5, blue: 0.6))
        case .sha:
            Text("西")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.4, green: 0.5, blue: 0.6))
        case .pei:
            Text("北")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.4, green: 0.5, blue: 0.6))
        case .haku:
            Text("白")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.5, green: 0.6, blue: 0.7))
        case .hatsu:
            Text("發")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 0.3, green: 0.65, blue: 0.5))
        case .chun:
            Text("中")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color(red: 1.0, green: 0.4, blue: 0.45))
        }
    }

    // MARK: - ペンギン
    @ViewBuilder
    private func penguinView() -> some View {
        ZStack {
            // 体（円形）
            Circle()
                .fill(Color(red: 0.5, green: 0.6, blue: 0.7))
                .frame(width: 14, height: 14)

            // お腹（白い楕円）
            Ellipse()
                .fill(Color.white.opacity(0.9))
                .frame(width: 8, height: 10)
                .offset(y: 1)

            // 目
            HStack(spacing: 3) {
                Circle()
                    .fill(Color.white)
                    .frame(width: 2.5, height: 2.5)
                Circle()
                    .fill(Color.white)
                    .frame(width: 2.5, height: 2.5)
            }
            .offset(y: -2)

            // くちばし
            Circle()
                .fill(Color(red: 1.0, green: 0.7, blue: 0.3))
                .frame(width: 2, height: 2)
                .offset(y: 1)
        }
        .frame(width: 16, height: 16)
    }

    private func kanjiNumber(_ num: Int) -> String {
        switch num {
        case 1: return "一"
        case 2: return "二"
        case 3: return "三"
        case 4: return "四"
        case 5: return "五"
        case 6: return "六"
        case 7: return "七"
        case 8: return "八"
        case 9: return "九"
        default: return "\(num)"
        }
    }
}

#Preview {
    HStack {
        PenguinTileFace(tile: .manzu(1))
        PenguinTileFace(tile: .pinzu(5))
        PenguinTileFace(tile: .souzu(9))
    }
    .frame(height: 56)
}
