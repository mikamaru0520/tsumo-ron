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

    // MARK: - Private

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
