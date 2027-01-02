/// 役どうしの関係のルール
///
/// 牌の形による組み合わせは、4面子1雀頭と七対子の全パターンを調べて、一度も同時に成立しなかったもの。
/// 状況による役は、最高位戦の競技規定（第43条・第48条）に合わせている。
public enum YakuRules {
    /// 役牌（枚数で選ぶため役のIDがない）を表すID
    public static let yakuhaiId = "yakuhai"

    /// 同時に成立しない役のID
    public static func conflicts(with id: String) -> Set<String> {
        conflictTable[id] ?? []
    }

    /// 和了の方法が決まっている役の、ツモかロンか
    public static func requiredWinType(of id: String) -> WinType? {
        switch id {
        case "tsumo", "haitei", "rinshan", "tenhou", "chiihou": .tsumo
        case "houtei", "chankan": .ron
        default: nil
        }
    }

    /// 親だけ・子だけの役の、親か子か
    public static func requiredPlayerType(of id: String) -> PlayerType? {
        switch id {
        case "tenhou": .dealer
        case "chiihou": .nonDealer
        default: nil
        }
    }

    /// 役の形に必ず含まれる役牌の翻数（小三元は三元牌の刻子が2つある）
    public static func includedYakuhaiCount(of id: String) -> Int {
        id == "shousangen" ? 2 : 0
    }

    /// 役の組み合わせと役牌の翻数が、1つの手で成立するか
    public static func isPossible(_ yakuIds: Set<String>, yakuhaiCount: Int) -> Bool {
        yakuIds.allSatisfy { conflicts(with: $0).isDisjoint(with: yakuIds) }
            && !impossibleTriples.contains { $0.isSubset(of: yakuIds) }
            && yakuhaiCount <= maximumYakuhaiCount(with: yakuIds)
    }

    /// 選んだ役と一緒に成立する、役牌の翻数の上限
    public static func maximumYakuhaiCount(with yakuIds: Set<String>) -> Int {
        guard conflicts(with: yakuhaiId).isDisjoint(with: yakuIds) else { return 0 }

        // 字牌の刻子に使える面子の数
        var melds = 4
        if yakuIds.contains("iipeikou") {
            melds = 2
            if yakuIds.contains("chankan") { melds = 1 }  // 搶槓で和了る順子が別に必要
        }
        if !yakuIds.isDisjoint(with: ["chantai", "chankan"]) {
            melds = min(melds, 3)  // 順子が1つ必要
        }
        if !yakuIds.isDisjoint(with: ["sanshoku_doujun", "ittsu"]) {
            melds = yakuIds.contains("iipeikou") ? 0 : 1
        }
        if yakuIds.contains("sanshoku_doukou") {
            melds -= 3
        }

        switch max(melds, 0) {
        case 0: return 0
        case 1: return 2   // 連風牌
        case 2: return yakuIds.contains("shousangen") ? 2 : 3
        default: return 4
        }
    }

    /// 選んだ役と和了り方なら、必ず一緒に成立する役（選んだ役は含まない）
    public static func impliedYaku(
        by yakuIds: Set<String>,
        yakuhaiCount: Int,
        isMenzen: Bool,
        winType: WinType
    ) -> Set<String> {
        guard !yakuIds.contains("chiitoitsu") else { return [] }

        let koutsu = requiredKoutsu(yakuIds: yakuIds, yakuhaiCount: yakuhaiCount)
        var implied: Set<String> = []
        if koutsu == 4 {
            implied.insert("toitoi")
        }
        if yakuIds.contains("shousangen") && (yakuhaiCount >= 3 || yakuIds.contains("iipeikou")) {
            // 三元牌以外は、1面子か同じ順子2つだけなので、数牌は必ず1色になる
            implied.insert("honitsu")
        }
        if isMenzen {
            let concealed = concealedKoutsu(of: koutsu, yakuIds: yakuIds, isMenzen: isMenzen, winType: winType)
            if concealed == 4 {
                implied.insert("suuankou")
            } else if concealed == 3 {
                implied.insert("sanankou")
            }
        }
        if isMenzen && yakuIds.contains("chankan")
            && (yakuIds.isSuperset(of: ["junchan", "chinitsu"])
                || yakuIds.isSuperset(of: ["pinfu", "chantai", "honitsu"])) {
            // 1色の123と789だけで作るため、同じ順子が2つできる
            implied.insert("iipeikou")
        }
        // 四暗刻単騎を選んでいるときの四暗刻のように、選んだ役と同時に数えない役は除く
        return implied.subtracting(yakuIds).filter { conflicts(with: $0).isDisjoint(with: yakuIds) }
    }

    // MARK: - 刻子の数

    /// 役に必要な刻子（槓子を含む）の数
    static func requiredKoutsu(yakuIds: Set<String>, yakuhaiCount: Int) -> Int {
        if !yakuIds.isDisjoint(with: ["toitoi", "honroutou"]) {
            return 4
        }
        let honors = honorKoutsu(yakuIds: yakuIds, yakuhaiCount: yakuhaiCount)
        if yakuIds.contains("sanshoku_doukou") {
            return min(3 + honors, 4)  // 数牌の刻子3つと、字牌の刻子は別になる
        }
        return max(honors, requiredKans(yakuIds: yakuIds), yakuIds.contains("sanankou") ? 3 : 0)
    }

    /// 字牌の刻子の数。2翻になるのは連風牌の1種類だけなので、残りは1つにつき1翻で数える
    static func honorKoutsu(yakuIds: Set<String>, yakuhaiCount: Int) -> Int {
        let dragons = yakuIds.contains("shousangen") ? 2 : 0
        let others = max(yakuhaiCount - dragons, 0)
        return dragons + (others <= 1 ? others : others - 1)
    }

    /// 役に必要な槓子の数
    static func requiredKans(yakuIds: Set<String>) -> Int {
        yakuIds.contains("sankantsu") ? 3 : (yakuIds.contains("rinshan") ? 1 : 0)
    }

    /// 刻子のうち、少なくとも暗刻になる数
    static func concealedKoutsu(of koutsu: Int, yakuIds: Set<String>, isMenzen: Bool, winType: WinType) -> Int {
        let required = yakuIds.contains("sanankou") ? 3 : 0
        guard isMenzen else { return required }

        // 門前はすべて暗刻になるが、ロンで完成した刻子だけは明刻になる（搶槓は順子で和了る）
        let canCompleteByRon = winType == .ron
            && !yakuIds.contains("chankan")
            && koutsu > max(requiredKans(yakuIds: yakuIds), required)
        return canCompleteByRon ? koutsu - 1 : koutsu
    }

    // MARK: - Private

    /// 2つずつなら成立するが、3つそろうと成立しない役
    private static let impossibleTriples: [Set<String>] = [
        ["iipeikou", "sanshoku_doujun", "rinshan"],
        ["iipeikou", "ittsu", "rinshan"],
        ["iipeikou", "shousangen", "chankan"],
        ["ittsu", "chinitsu", "rinshan"],
        ["sanankou", "junchan", "chinitsu"],
        ["sankantsu", "junchan", "chinitsu"],
        ["junchan", "chinitsu", "rinshan"]
    ]

    /// 片方の役から見た組み合わせ（逆向きは conflictTable で補う）
    private static let conflictPairs: [String: [String]] = [
        // 状況による役
        "riichi": ["double_riichi"],
        "ippatsu": ["rinshan"],  // 槓をすると一発は消える
        "haitei": ["rinshan"],   // 海底牌と嶺上牌は別の牌
        "houtei": ["chankan"],   // 加槓した牌は捨て牌ではない
        "rinshan": ["pinfu", "chiitoitsu", "ryanpeikou"],
        "chankan": ["chiitoitsu", "toitoi", "honroutou", "ryanpeikou"],

        // 牌の形による役
        "pinfu": ["chiitoitsu", "toitoi", "sanshoku_doukou", "sanankou", "sankantsu", "shousangen", "honroutou", "yakuhai"],
        "tanyao": ["ittsu", "chantai", "shousangen", "honroutou", "junchan", "honitsu", "yakuhai"],
        "iipeikou": ["chiitoitsu", "toitoi", "sanshoku_doukou", "sanankou", "sankantsu", "honroutou", "ryanpeikou"],
        "chiitoitsu": [
            "toitoi", "sanshoku_doujun", "sanshoku_doukou", "ittsu", "chantai", "sanankou", "sankantsu",
            "shousangen", "ryanpeikou", "junchan", "yakuhai"
        ],
        "toitoi": ["sanshoku_doujun", "ittsu", "chantai", "ryanpeikou", "junchan"],
        "sanshoku_doujun": [
            "sanshoku_doukou", "ittsu", "sanankou", "sankantsu", "shousangen", "honroutou", "ryanpeikou",
            "honitsu", "chinitsu"
        ],
        "sanshoku_doukou": ["ittsu", "shousangen", "ryanpeikou", "honitsu", "chinitsu"],
        "ittsu": ["chantai", "sanankou", "sankantsu", "shousangen", "honroutou", "ryanpeikou", "junchan"],
        "chantai": ["honroutou", "junchan", "chinitsu"],
        "sanankou": ["ryanpeikou"],
        "sankantsu": ["ryanpeikou"],
        "shousangen": ["ryanpeikou", "junchan", "chinitsu"],
        "honroutou": ["ryanpeikou", "junchan", "chinitsu"],
        "ryanpeikou": ["yakuhai"],
        "junchan": ["honitsu", "yakuhai"],
        "honitsu": ["chinitsu"],
        "chinitsu": ["yakuhai"],

        // 役満
        "kokushi": [
            "suuankou", "daisangen", "shousuushii", "daisuushii", "tsuuiisou", "chinroutou", "ryuuiisou",
            "chuuren", "suukantsu"
        ],
        "chuuren": [
            "suuankou", "daisangen", "shousuushii", "daisuushii", "tsuuiisou", "chinroutou", "ryuuiisou",
            "suukantsu"
        ],
        "daisangen": ["shousuushii", "daisuushii", "chinroutou", "ryuuiisou"],
        "shousuushii": ["daisuushii", "chinroutou", "ryuuiisou"],
        "daisuushii": ["chinroutou", "ryuuiisou"],
        "tsuuiisou": ["chinroutou", "ryuuiisou"],
        "chinroutou": ["ryuuiisou"],
        "tenhou": ["chiihou", "suukantsu"],  // 天和・地和は槓をすると消える
        "chiihou": ["suukantsu"]
    ]

    private static let conflictTable: [String: Set<String>] = {
        var table: [String: Set<String>] = [:]
        func add(_ a: String, _ b: String) {
            table[a, default: []].insert(b)
            table[b, default: []].insert(a)
        }

        for (id, others) in conflictPairs {
            for other in others {
                add(id, other)
            }
        }

        // ツモの役とロンの役は同時に成立しない
        let ids = Array(YakuDefinition.definitions.keys)
        for tsumoYaku in ids where requiredWinType(of: tsumoYaku) == .tsumo {
            for ronYaku in ids where requiredWinType(of: ronYaku) == .ron {
                add(tsumoYaku, ronYaku)
            }
        }
        return table
    }()
}
