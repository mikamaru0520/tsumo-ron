/// 点数計算ロジック
public struct ScoreCalculator: Sendable {
    public init() {}

    /// 点数を計算する
    /// - Parameters:
    ///   - kiriageMangan: 切り上げ満貫（4翻30符・3翻60符を満貫とする）を採用するか
    ///   - kazoeYakuman: 数え役満（13翻以上を役満とする）を採用するか。採用しない場合は三倍満になる
    public func calculate(hand: Hand, kiriageMangan: Bool = false, kazoeYakuman: Bool = true) -> Score {
        let base = basePoints(hand: hand, kiriageMangan: kiriageMangan, kazoeYakuman: kazoeYakuman)
        return Score(
            hand: hand,
            payment: payment(basePoints: base, playerType: hand.playerType, winType: hand.winType)
        )
    }

    // MARK: - Private

    /// 基本点を求める
    private func basePoints(hand: Hand, kiriageMangan: Bool, kazoeYakuman: Bool) -> Int {
        // 役満: 通常の役とドラは点数に影響しない。複合した役満は倍数で数える
        let yakumanHan = hand.yaku.filter(\.isYakuman).reduce(0) { $0 + $1.han }
        if yakumanHan > 0 {
            return 8000 * (yakumanHan / 13)
        }

        switch hand.totalHan {
        case 13... where kazoeYakuman:
            return 8000  // 数え役満（何翻でも役満1つ分）
        case 11...:
            return 6000  // 三倍満
        case 8...10:
            return 4000  // 倍満
        case 6...7:
            return 3000  // 跳満
        case 5:
            return 2000  // 満貫
        default:
            let base = hand.fu * (1 << (2 + hand.totalHan))
            // 4翻30符と3翻60符の基本点は1920
            if kiriageMangan && base == 1920 {
                return 2000
            }
            return min(base, 2000)  // 満貫が上限
        }
    }

    /// 基本点から支払いを求める
    private func payment(basePoints: Int, playerType: PlayerType, winType: WinType) -> Payment {
        switch (playerType, winType) {
        case (.dealer, .tsumo):
            return .dealerTsumo(fromEach: roundUp(basePoints * 2))
        case (.dealer, .ron):
            return .dealerRon(total: roundUp(basePoints * 6))
        case (.nonDealer, .tsumo):
            return .nonDealerTsumo(
                fromDealer: roundUp(basePoints * 2),
                fromNonDealer: roundUp(basePoints)
            )
        case (.nonDealer, .ron):
            return .nonDealerRon(total: roundUp(basePoints * 4))
        }
    }

    /// 100点単位に切り上げ
    private func roundUp(_ points: Int) -> Int {
        ((points + 99) / 100) * 100
    }
}
