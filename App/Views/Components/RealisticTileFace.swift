import SwiftUI
import TsumoRonCore

/// 実物に近い牌の絵柄（32×48 の範囲に描く）
/// 並びと色は https://github.com/FluffyStuff/riichi-mahjong-tiles（CC0）を参考にしている
struct RealisticTileFace: View {
    let tile: Tile

    private nonisolated static let ink = Color(red: 0.13, green: 0.15, blue: 0.2)
    private nonisolated static let blue = Color(red: 0.12, green: 0.2, blue: 0.48)
    private nonisolated static let red = Color(red: 0.78, green: 0.18, blue: 0.2)
    private nonisolated static let green = Color(red: 0.05, green: 0.42, blue: 0.24)

    var body: some View {
        content
            .frame(width: 32, height: 48)
    }

    @ViewBuilder
    private var content: some View {
        switch tile {
        case .manzu:
            VStack(spacing: 0) {
                mincho(tile.displayNumber ?? "", size: 21, color: Self.ink)
                mincho("萬", size: 23, color: Self.red)
            }
        case .pinzu(let number):
            Canvas { context, _ in
                for dot in Self.dots(number) {
                    Self.draw(dot, in: context)
                }
            }
        case .souzu(1):
            Canvas { context, _ in
                Self.drawBird(in: context)
            }
        case .souzu(let number):
            Canvas { context, _ in
                for stick in Self.sticks(number) {
                    Self.draw(stick, in: context)
                }
            }
        case .jihai(let type):
            // 白は実物と同じく無地
            mincho(tile.displayJihai ?? "", size: 31, color: Self.color(of: type))
        }
    }

    private func mincho(_ text: String, size: CGFloat, color: Color) -> some View {
        Text(text)
            .font(.custom("HiraMinProN-W6", fixedSize: size))
            .foregroundStyle(color)
            .fixedSize()
            .frame(height: size + 1)
    }

    private static func color(of type: JihaiType) -> Color {
        switch type {
        case .hatsu: green
        case .chun: red
        default: ink
        }
    }

    // MARK: - 筒子

    private struct Dot {
        let x: CGFloat
        let y: CGFloat
        let radius: CGFloat
        var color = RealisticTileFace.blue
    }

    private static func dots(_ number: Int) -> [Dot] {
        switch number {
        case 1:
            [Dot(x: 16, y: 24, radius: 14)]
        case 2:
            [12, 36].map { Dot(x: 16, y: $0, radius: 9) }
        case 3:
            [Dot(x: 7, y: 8, radius: 6.5), Dot(x: 16, y: 24, radius: 6.5, color: red), Dot(x: 25, y: 40, radius: 6.5)]
        case 4:
            grid(xs: [8, 24], ys: [11, 37], radius: 7)
        case 5:
            grid(xs: [7, 25], ys: [9, 39], radius: 6.5) + [Dot(x: 16, y: 24, radius: 6.5, color: red)]
        case 6:
            grid(xs: [9, 23], ys: [8], radius: 6.5) + grid(xs: [9, 23], ys: [26, 40], radius: 6.5, color: red)
        case 7:
            [Dot(x: 6, y: 5.5, radius: 5), Dot(x: 16, y: 10, radius: 5), Dot(x: 26, y: 14.5, radius: 5)]
                + grid(xs: [10, 22], ys: [29, 41.5], radius: 5.5, color: red)
        case 8:
            grid(xs: [9.5, 22.5], ys: [6, 18, 30, 42], radius: 5.5)
        case 9:
            grid(xs: [5.5, 16, 26.5], ys: [8, 40], radius: 5) + grid(xs: [5.5, 16, 26.5], ys: [24], radius: 5, color: red)
        default:
            []
        }
    }

    private static func grid(xs: [CGFloat], ys: [CGFloat], radius: CGFloat, color: Color = blue) -> [Dot] {
        ys.flatMap { y in xs.map { Dot(x: $0, y: y, radius: radius, color: color) } }
    }

    private static func draw(_ dot: Dot, in context: GraphicsContext) {
        func circle(_ ratio: CGFloat) -> Path {
            let r = dot.radius * ratio
            return Path(ellipseIn: CGRect(x: dot.x - r, y: dot.y - r, width: r * 2, height: r * 2))
        }

        context.fill(circle(1), with: .color(dot.color))

        if dot.radius > 10 {
            // 一筒は大きいので、花びらの輪と赤い中心を描く
            for i in 0..<16 {
                let angle = CGFloat(i) * .pi / 8
                var petal = Path()
                petal.move(to: CGPoint(x: dot.x + cos(angle) * dot.radius * 0.64, y: dot.y + sin(angle) * dot.radius * 0.64))
                petal.addLine(to: CGPoint(x: dot.x + cos(angle) * dot.radius * 0.84, y: dot.y + sin(angle) * dot.radius * 0.84))
                context.stroke(petal, with: .color(.white), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }
            context.fill(circle(0.5), with: .color(.white))
            context.fill(circle(0.42), with: .color(red))
            context.fill(circle(0.14), with: .color(.white))
        } else {
            context.stroke(circle(0.62), with: .color(.white), lineWidth: 1)
            context.fill(circle(0.2), with: .color(.white))
        }
    }

    // MARK: - 索子

    private struct Stick {
        let from: CGPoint
        let to: CGPoint
        var color = RealisticTileFace.green

        init(from: CGPoint, to: CGPoint) {
            self.from = from
            self.to = to
        }

        init(x: CGFloat, y: CGFloat, length: CGFloat, color: Color = RealisticTileFace.green) {
            from = CGPoint(x: x, y: y - length / 2)
            to = CGPoint(x: x, y: y + length / 2)
            self.color = color
        }
    }

    private static func sticks(_ number: Int) -> [Stick] {
        let long: CGFloat = 16
        let short: CGFloat = 9
        switch number {
        case 2:
            return [12, 36].map { Stick(x: 16, y: $0, length: long) }
        case 3:
            return [Stick(x: 16, y: 12, length: long)] + column(xs: [6, 26], ys: [36], length: long)
        case 4:
            return column(xs: [8, 24], ys: [12, 36], length: long)
        case 5:
            return column(xs: [5, 27], ys: [12, 36], length: long) + [Stick(x: 16, y: 24, length: long, color: red)]
        case 6:
            return column(xs: [5, 16, 27], ys: [12, 36], length: long)
        case 7:
            return [Stick(x: 16, y: 7, length: short, color: red)] + column(xs: [5, 16, 27], ys: [24, 41], length: short)
        case 8:
            // 上段は中央が山、下段は中央が谷になる
            return column(xs: [4, 28], ys: [12, 36], length: long) + [
                Stick(from: CGPoint(x: 9, y: 18), to: CGPoint(x: 15, y: 10)),
                Stick(from: CGPoint(x: 23, y: 18), to: CGPoint(x: 17, y: 10)),
                Stick(from: CGPoint(x: 9, y: 30), to: CGPoint(x: 15, y: 38)),
                Stick(from: CGPoint(x: 23, y: 30), to: CGPoint(x: 17, y: 38))
            ]
        case 9:
            return column(xs: [5, 27], ys: [7, 24, 41], length: short)
                + column(xs: [16], ys: [7, 24, 41], length: short, color: red)
        default:
            return []
        }
    }

    private static func column(xs: [CGFloat], ys: [CGFloat], length: CGFloat, color: Color = green) -> [Stick] {
        ys.flatMap { y in xs.map { Stick(x: $0, y: y, length: length, color: color) } }
    }

    private static func draw(_ stick: Stick, in context: GraphicsContext) {
        var path = Path()
        path.move(to: stick.from)
        path.addLine(to: stick.to)
        context.stroke(path, with: .color(stick.color), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        // 竹の節
        let middle = CGPoint(x: (stick.from.x + stick.to.x) / 2, y: (stick.from.y + stick.to.y) / 2)
        for end in [stick.from, stick.to] {
            var shine = Path()
            shine.move(to: CGPoint(x: middle.x + (end.x - middle.x) * 0.35, y: middle.y + (end.y - middle.y) * 0.35))
            shine.addLine(to: CGPoint(x: middle.x + (end.x - middle.x) * 0.9, y: middle.y + (end.y - middle.y) * 0.9))
            context.stroke(shine, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
        }
    }

    /// 一索（鳥）
    private static func drawBird(in context: GraphicsContext) {
        func ellipse(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h))
        }
        func line(_ points: [CGPoint], _ color: Color, _ width: CGFloat) {
            var path = Path()
            path.addLines(points)
            context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
        }

        // 広げた尾羽
        for i in 0..<7 {
            let angle = CGFloat.pi * (1.02 + CGFloat(i) * 0.16)
            let tip = CGPoint(x: 18 + cos(angle) * 11, y: 21 + sin(angle) * 15)
            line([CGPoint(x: 18, y: 27), tip], green, 5)
        }
        for i in 0..<7 {
            let angle = CGFloat.pi * (1.02 + CGFloat(i) * 0.16)
            context.fill(ellipse(18 + cos(angle) * 11, 21 + sin(angle) * 15, 2.6, 2.6), with: .color(.white))
        }

        // 足
        line([CGPoint(x: 15, y: 36), CGPoint(x: 14, y: 45), CGPoint(x: 11, y: 45)], red, 1.6)
        line([CGPoint(x: 20, y: 36), CGPoint(x: 20, y: 45), CGPoint(x: 17, y: 45)], red, 1.6)

        // 体と頭
        let body = ellipse(18, 32, 20, 11)
        context.fill(body, with: .color(.white))
        context.stroke(body, with: .color(ink), lineWidth: 1.4)
        line([CGPoint(x: 18, y: 32), CGPoint(x: 23, y: 32)], green, 2)
        let head = ellipse(9, 24, 8, 8)
        context.fill(head, with: .color(.white))
        context.stroke(head, with: .color(ink), lineWidth: 1.4)
        context.fill(ellipse(8.5, 23.5, 1.8, 1.8), with: .color(ink))
        line([CGPoint(x: 4.5, y: 24.5), CGPoint(x: 2, y: 25.5)], red, 2)
    }
}

#Preview {
    HStack {
        ForEach([1, 5, 8, 9], id: \.self) { number in
            VStack {
                RealisticTileFace(tile: .manzu(number))
                RealisticTileFace(tile: .pinzu(number))
                RealisticTileFace(tile: .souzu(number))
            }
        }
    }
}
