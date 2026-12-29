import SwiftUI
import TsumoRonCore

/// 数字と種類だけの牌の絵柄
struct NumberTileFace: View {
    let tile: Tile

    var body: some View {
        if let number = tile.number, let suit = tile.displaySuit {
            VStack(spacing: 0) {
                Text(verbatim: "\(number)")
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                Text(suit)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
            }
            .foregroundStyle(color)
        } else {
            Text(tile.displayJihai ?? "白")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(color)
        }
    }

    private var color: Color {
        switch tile {
        case .manzu, .jihai(.chun): .appManzu
        case .pinzu: .appPinzu
        case .souzu, .jihai(.hatsu): Color(red: 0.05, green: 0.5, blue: 0.2)
        case .jihai: .appTextPrimary
        }
    }
}

#Preview {
    HStack {
        NumberTileFace(tile: .manzu(5))
        NumberTileFace(tile: .pinzu(5))
        NumberTileFace(tile: .souzu(9))
        NumberTileFace(tile: .jihai(.haku))
    }
}
