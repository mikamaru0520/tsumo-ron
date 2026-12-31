import Testing
@testable import TsumoRonCore

/// 最高位戦の競技規定との照合
/// https://saikouisen.com/pdf/saikouisen_regulation.pdf
@Suite("最高位戦の規定との照合")
struct RegulationTests {
    struct Row: Sendable {
        let han: Int
        let fu: Int
        let dealerRon: Int?     // ロンのない組み合わせ（平和ツモ）は nil
        let dealerTsumo: Int?   // ツモのない組み合わせ（七対子2翻）は nil
        let childRon: Int?
        let childTsumo: [Int]?  // [子の支払い, 親の支払い]

        init(_ han: Int, _ fu: Int, _ dealerRon: Int?, _ dealerTsumo: Int?, _ childRon: Int?, _ childTsumo: [Int]?) {
            self.han = han
            self.fu = fu
            self.dealerRon = dealerRon
            self.dealerTsumo = dealerTsumo
            self.childRon = childRon
            self.childTsumo = childTsumo
        }
    }

    /// 第47条の和了点の表
    static let rows: [Row] = [
        Row(1, 30, 1500, 500, 1000, [300, 500]),
        Row(1, 40, 2000, 700, 1300, [400, 700]),
        Row(1, 50, 2400, 800, 1600, [400, 800]),
        Row(1, 60, 2900, 1000, 2000, [500, 1000]),
        Row(1, 70, 3400, 1200, 2300, [600, 1200]),
        Row(1, 80, 3900, 1300, 2600, [700, 1300]),
        Row(1, 90, 4400, 1500, 2900, [800, 1500]),
        Row(1, 100, 4800, 1600, 3200, [800, 1600]),
        Row(2, 20, nil, 700, nil, [400, 700]),
        Row(2, 25, 2400, nil, 1600, nil),
        Row(2, 30, 2900, 1000, 2000, [500, 1000]),
        Row(2, 40, 3900, 1300, 2600, [700, 1300]),
        Row(2, 50, 4800, 1600, 3200, [800, 1600]),
        Row(2, 60, 5800, 2000, 3900, [1000, 2000]),
        Row(2, 70, 6800, 2300, 4500, [1200, 2300]),
        Row(2, 80, 7700, 2600, 5200, [1300, 2600]),
        Row(2, 90, 8700, 2900, 5800, [1500, 2900]),
        Row(2, 100, 9600, 3200, 6400, [1600, 3200]),
        Row(2, 110, 10600, 3600, 7100, [1800, 3600]),
        Row(3, 20, nil, 1300, nil, [700, 1300]),
        Row(3, 25, 4800, 1600, 3200, [800, 1600]),
        Row(3, 30, 5800, 2000, 3900, [1000, 2000]),
        Row(3, 40, 7700, 2600, 5200, [1300, 2600]),
        Row(3, 50, 9600, 3200, 6400, [1600, 3200]),
        Row(3, 60, 12000, 4000, 8000, [2000, 4000]),
        Row(3, 110, 12000, 4000, 8000, [2000, 4000]),
        Row(4, 20, nil, 2600, nil, [1300, 2600]),
        Row(4, 25, 9600, 3200, 6400, [1600, 3200]),
        Row(4, 30, 12000, 4000, 8000, [2000, 4000]),
        Row(4, 110, 12000, 4000, 8000, [2000, 4000]),
        Row(5, 30, 12000, 4000, 8000, [2000, 4000]),
        Row(6, 30, 18000, 6000, 12000, [3000, 6000]),
        Row(7, 30, 18000, 6000, 12000, [3000, 6000]),
        Row(8, 30, 24000, 8000, 16000, [4000, 8000]),
        Row(10, 30, 24000, 8000, 16000, [4000, 8000]),
        Row(11, 30, 36000, 12000, 24000, [6000, 12000]),
        Row(13, 30, 36000, 12000, 24000, [6000, 12000])
    ]

    @Test("第47条 和了点の表（切り上げ満貫あり・数え役満なし）", arguments: rows)
    func scoreTable(row: Row) {
        func payment(_ player: PlayerType, _ win: WinType) -> Payment {
            ScoreCalculator().calculate(
                hand: Hand(yaku: [Yaku(id: "test", name: "テスト役", han: row.han)], fu: row.fu, playerType: player, winType: win),
                kiriageMangan: true,
                kazoeYakuman: false
            ).payment
        }

        if let expected = row.dealerRon {
            #expect(payment(.dealer, .ron).totalPoints == expected)
        }
        if let expected = row.childRon {
            #expect(payment(.nonDealer, .ron).totalPoints == expected)
        }
        if let expected = row.dealerTsumo {
            #expect(payment(.dealer, .tsumo).totalPoints == expected * 3)
        }
        if let expected = row.childTsumo {
            guard case .nonDealerTsumo(let fromDealer, let fromNonDealer) = payment(.nonDealer, .tsumo) else {
                Issue.record("子のツモの支払いになっていない")
                return
            }
            #expect([fromNonDealer, fromDealer] == expected)
        }
    }

    @Test("第49条 役と和了り方ごとの最低の符", arguments: [
        // (役, 役牌の翻数, 門前か, 和了り方, 最低の符)
        (["riichi"], 0, true, WinType.ron, 40),
        (["tsumo"], 0, true, .tsumo, 30),
        (["tanyao"], 0, false, .ron, 30),
        (["tanyao"], 0, false, .tsumo, 30),
        ([], 1, true, .ron, 40),
        (["toitoi"], 0, false, .ron, 30),
        (["toitoi"], 0, true, .ron, 50),
        (["sanankou"], 0, true, .tsumo, 40),
        (["sanankou"], 0, true, .ron, 50),
        (["sanankou"], 0, false, .ron, 40),
        (["honroutou", "toitoi"], 0, false, .ron, 40),
        (["sankantsu"], 0, false, .ron, 50),
        (["sankantsu"], 0, true, .tsumo, 70),
        (["shousangen"], 2, false, .ron, 30),
        (["shousangen"], 2, true, .ron, 50),
        (["rinshan"], 0, false, .tsumo, 30),
        (["rinshan", "tsumo"], 1, true, .tsumo, 50)
    ])
    func minimumFu(yaku: [String], yakuhai: Int, isMenzen: Bool, winType: WinType, expected: Int) {
        let fu = FuRules.minimumFu(yakuIds: Set(yaku), yakuhaiCount: yakuhai, isMenzen: isMenzen, winType: winType)
        #expect(fu == expected)
    }
}
