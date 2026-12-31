import Testing
@testable import TsumoRonCore

@Suite("点数計算のテスト")
struct ScoreCalculatorTests {
    let calculator = ScoreCalculator()

    @Test("子 30符1翻 ロン")
    func childRon30Fu1Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 1)],
            fu: 30,
            playerType: .nonDealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .nonDealerRon(let total) = score.payment {
            #expect(total == 1000)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }
    }

    @Test("子 30符2翻 ロン")
    func childRon30Fu2Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 2)],
            fu: 30,
            playerType: .nonDealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .nonDealerRon(let total) = score.payment {
            #expect(total == 2000)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }
    }

    @Test("子 30符3翻 ロン")
    func childRon30Fu3Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 3)],
            fu: 30,
            playerType: .nonDealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .nonDealerRon(let total) = score.payment {
            #expect(total == 3900)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }
    }

    @Test("子 30符4翻 ロン（切り上げ満貫あり）")
    func childRon30Fu4Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 4)],
            fu: 30,
            playerType: .nonDealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand, kiriageMangan: true)

        if case .nonDealerRon(let total) = score.payment {
            #expect(total == 8000)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }
    }

    @Test("親 30符1翻 ロン")
    func dealerRon30Fu1Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 1)],
            fu: 30,
            playerType: .dealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .dealerRon(let total) = score.payment {
            #expect(total == 1500)
        } else {
            Issue.record("Expected dealerRon payment")
        }
    }

    @Test("親 30符2翻 ロン")
    func dealerRon30Fu2Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 2)],
            fu: 30,
            playerType: .dealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .dealerRon(let total) = score.payment {
            #expect(total == 2900)
        } else {
            Issue.record("Expected dealerRon payment")
        }
    }

    @Test("子 30符1翻 ツモ")
    func childTsumo30Fu1Han() {
        let hand = Hand(
            yaku: [Yaku(id: "tsumo", name: "門前清自摸和", han: 1)],
            fu: 30,
            playerType: .nonDealer,
            winType: .tsumo
        )
        let score = calculator.calculate(hand: hand)

        if case .nonDealerTsumo(let fromDealer, let fromNonDealer) = score.payment {
            #expect(fromDealer == 500)
            #expect(fromNonDealer == 300)
        } else {
            Issue.record("Expected nonDealerTsumo payment")
        }
    }

    @Test("親 30符1翻 ツモ")
    func dealerTsumo30Fu1Han() {
        let hand = Hand(
            yaku: [Yaku(id: "test", name: "テスト役", han: 1)],
            fu: 30,
            playerType: .dealer,
            winType: .tsumo
        )
        let score = calculator.calculate(hand: hand)

        if case .dealerTsumo(let fromEach) = score.payment {
            #expect(fromEach == 500)
        } else {
            Issue.record("Expected dealerTsumo payment")
        }
    }

    @Test("役満（子ロン）")
    func yakumanChildRon() {
        let hand = Hand(
            yaku: [Yaku(id: "kokushi", name: "国士無双", han: 13)],
            fu: 30,
            playerType: .nonDealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .nonDealerRon(let total) = score.payment {
            #expect(total == 32000)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }
    }

    @Test("役満（親ロン）")
    func yakumanDealerRon() {
        let hand = Hand(
            yaku: [Yaku(id: "suuankou", name: "四暗刻", han: 13)],
            fu: 30,
            playerType: .dealer,
            winType: .ron
        )
        let score = calculator.calculate(hand: hand)

        if case .dealerRon(let total) = score.payment {
            #expect(total == 48000)
        } else {
            Issue.record("Expected dealerRon payment")
        }
    }

    /// 期待する支払い（基本点から求めた点数を直接記載）
    struct Expected: Sendable {
        let han: Int
        let fu: Int
        let childRon: Int
        let dealerRon: Int
        let childTsumoFromDealer: Int
        let childTsumoFromChild: Int
        let dealerTsumo: Int
    }

    static let expectedScores: [Expected] = [
        // 4翻でも満貫に届かない符
        Expected(han: 4, fu: 20, childRon: 5200, dealerRon: 7700, childTsumoFromDealer: 2600, childTsumoFromChild: 1300, dealerTsumo: 2600),
        Expected(han: 4, fu: 25, childRon: 6400, dealerRon: 9600, childTsumoFromDealer: 3200, childTsumoFromChild: 1600, dealerTsumo: 3200),
    ]
    // 満貫（5翻）
    + [5].map { Expected(han: $0, fu: 30, childRon: 8000, dealerRon: 12000, childTsumoFromDealer: 4000, childTsumoFromChild: 2000, dealerTsumo: 4000) }
    // 跳満（6-7翻）
    + [6, 7].map { Expected(han: $0, fu: 30, childRon: 12000, dealerRon: 18000, childTsumoFromDealer: 6000, childTsumoFromChild: 3000, dealerTsumo: 6000) }
    // 倍満（8-10翻）
    + [8, 9, 10].map { Expected(han: $0, fu: 30, childRon: 16000, dealerRon: 24000, childTsumoFromDealer: 8000, childTsumoFromChild: 4000, dealerTsumo: 8000) }
    // 三倍満（11-12翻）
    + [11, 12].map { Expected(han: $0, fu: 30, childRon: 24000, dealerRon: 36000, childTsumoFromDealer: 12000, childTsumoFromChild: 6000, dealerTsumo: 12000) }

    @Test("4翻20・25符と5〜12翻の点数（親子・ツモロン）", arguments: expectedScores)
    func limitScores(expected: Expected) {
        func payment(_ playerType: PlayerType, _ winType: WinType) -> Payment {
            calculator.calculate(hand: Hand(
                yaku: [Yaku(id: "test", name: "テスト役", han: expected.han)],
                fu: expected.fu,
                playerType: playerType,
                winType: winType
            )).payment
        }

        if case .nonDealerRon(let total) = payment(.nonDealer, .ron) {
            #expect(total == expected.childRon)
        } else {
            Issue.record("Expected nonDealerRon payment")
        }

        if case .dealerRon(let total) = payment(.dealer, .ron) {
            #expect(total == expected.dealerRon)
        } else {
            Issue.record("Expected dealerRon payment")
        }

        if case .nonDealerTsumo(let fromDealer, let fromNonDealer) = payment(.nonDealer, .tsumo) {
            #expect(fromDealer == expected.childTsumoFromDealer)
            #expect(fromNonDealer == expected.childTsumoFromChild)
        } else {
            Issue.record("Expected nonDealerTsumo payment")
        }

        if case .dealerTsumo(let fromEach) = payment(.dealer, .tsumo) {
            #expect(fromEach == expected.dealerTsumo)
        } else {
            Issue.record("Expected dealerTsumo payment")
        }
    }

    private func childRon(_ yaku: [Yaku], fu: Int = 30, kiriageMangan: Bool = false) -> Int {
        calculator.calculate(
            hand: Hand(yaku: yaku, fu: fu, playerType: .nonDealer, winType: .ron),
            kiriageMangan: kiriageMangan
        ).payment.totalPoints
    }

    @Test("切り上げ満貫は4翻30符と3翻60符だけに影響する")
    func kiriageMangan() {
        func yaku(_ han: Int) -> [Yaku] { [Yaku(id: "test", name: "テスト役", han: han)] }

        #expect(childRon(yaku(4), fu: 30) == 7700)
        #expect(childRon(yaku(3), fu: 60) == 7700)
        #expect(childRon(yaku(4), fu: 30, kiriageMangan: true) == 8000)
        #expect(childRon(yaku(3), fu: 60, kiriageMangan: true) == 8000)

        // 他の符・翻は変わらない
        #expect(childRon(yaku(4), fu: 25, kiriageMangan: true) == 6400)
        #expect(childRon(yaku(3), fu: 50, kiriageMangan: true) == 6400)
        #expect(childRon(yaku(4), fu: 40) == 8000)
        #expect(childRon(yaku(3), fu: 70) == 8000)
    }

    @Test("数え役満は26翻以上でも役満1つ分")
    func kazoeYakumanIsSingle() {
        #expect(childRon([Yaku(id: "test", name: "テスト役", han: 13)]) == 32000)
        #expect(childRon([Yaku(id: "test", name: "テスト役", han: 26)]) == 32000)
        // ドラだけで13翻以上あっても役満とは数えない
        #expect(childRon([
            Yaku(id: "test", name: "テスト役", han: 13),
            Yaku(id: "dora", name: "ドラ", han: 13)
        ]) == 32000)
    }

    @Test("役満に通常の役とドラは加算されず、役満の複合は加算される")
    func yakumanIgnoresOthers() {
        let daisangen = Yaku(id: "daisangen", name: "大三元", han: 13, isYakuman: true)
        let tsuuiisou = Yaku(id: "tsuuiisou", name: "字一色", han: 13, isYakuman: true)
        let daisuushii = Yaku(id: "daisuushii", name: "大四喜", han: 13, isYakuman: true)
        let dora = Yaku(id: "dora", name: "ドラ", han: 13)

        #expect(childRon([daisangen, dora]) == 32000)
        #expect(childRon([daisangen, tsuuiisou]) == 64000)
        #expect(childRon([daisuushii]) == 32000)
        #expect(childRon([daisuushii, tsuuiisou]) == 64000)
    }
}
