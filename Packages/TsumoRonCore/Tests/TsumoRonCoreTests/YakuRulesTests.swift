import Testing
@testable import TsumoRonCore

@Suite("役の組み合わせのテスト")
struct YakuRulesTests {
    @Test("排他の表に、存在しない役のIDがない")
    func conflictIdsExist() {
        let known = Set(YakuDefinition.definitions.keys).union([YakuRules.yakuhaiId])
        for id in known {
            let conflicts = YakuRules.conflicts(with: id)
            #expect(conflicts.isSubset(of: known), "\(id): \(conflicts.subtracting(known))")
            #expect(!conflicts.contains(id), "\(id) が自分自身と排他になっている")
        }
    }

    @Test("排他は両方向で同じになる")
    func conflictsAreSymmetric() {
        for id in YakuDefinition.definitions.keys {
            for other in YakuRules.conflicts(with: id) {
                #expect(YakuRules.conflicts(with: other).contains(id), "\(id) と \(other)")
            }
        }
    }

    @Test("同時に成立しない役", arguments: [
        ("chiitoitsu", "toitoi"), ("tanyao", "yakuhai"), ("haitei", "houtei"), ("ippatsu", "rinshan"),
        ("tsumo", "chankan"), ("sanshoku_doujun", "ittsu"), ("pinfu", "yakuhai"), ("tenhou", "chiihou")
    ])
    func impossiblePairs(a: String, b: String) {
        #expect(YakuRules.conflicts(with: a).contains(b))
    }

    @Test("同時に成立する役", arguments: [
        ("chiitoitsu", "tanyao"), ("chiitoitsu", "honroutou"), ("chiitoitsu", "honitsu"), ("toitoi", "sanankou"),
        ("toitoi", "honroutou"), ("pinfu", "honitsu"), ("tanyao", "sanshoku_doujun"), ("chantai", "sanshoku_doujun"),
        ("ittsu", "chinitsu"), ("shousangen", "yakuhai"), ("tsumo", "haitei"), ("ippatsu", "chankan"),
        ("ippatsu", "haitei"), ("daisangen", "tsuuiisou"), ("suuankou", "suukantsu")
    ])
    func possiblePairs(a: String, b: String) {
        #expect(!YakuRules.conflicts(with: a).contains(b))
    }

    @Test("すべての役が、画面の並びに1回ずつ入っている")
    func displayOrderCoversAllYaku() {
        #expect(YakuDefinition.displayOrder.count == YakuDefinition.definitions.count)
        #expect(Set(YakuDefinition.displayOrder) == Set(YakuDefinition.definitions.keys))
        #expect(YakuDefinition.groupedByHan.map(\.han) == [1, 2, 3, 6, 13])
    }

    @Test("2つずつなら成立しても、3つそろうと成立しない組み合わせ", arguments: [
        (["iipeikou", "sanshoku_doujun"], 1), (["iipeikou", "ittsu"], 1),
        (["sanshoku_doukou", "chantai"], 1), (["sanshoku_doukou", "chankan"], 1),
        (["iipeikou", "sanshoku_doujun", "rinshan"], 0), (["iipeikou", "ittsu", "rinshan"], 0),
        (["iipeikou", "shousangen", "chankan"], 2), (["ittsu", "chinitsu", "rinshan"], 0),
        (["sanankou", "junchan", "chinitsu"], 0), (["sankantsu", "junchan", "chinitsu"], 0),
        (["junchan", "chinitsu", "rinshan"], 0)
    ])
    func impossibleTriples(yakuIds: [String], yakuhaiCount: Int) {
        #expect(!YakuRules.isPossible(Set(yakuIds), yakuhaiCount: yakuhaiCount))
    }

    @Test("役牌の翻数の上限は、ほかの役で使う面子の数で決まる", arguments: [
        ([], 4), (["toitoi"], 4), (["pinfu"], 0), (["sanshoku_doujun"], 2), (["ittsu"], 2),
        (["iipeikou"], 3), (["sanshoku_doukou"], 2), (["iipeikou", "shousangen"], 2)
    ])
    func maximumYakuhaiCount(yakuIds: [String], expected: Int) {
        #expect(YakuRules.maximumYakuhaiCount(with: Set(yakuIds)) == expected)
    }

    @Test("必ず一緒に付く役", arguments: [
        (["toitoi"], 0, true, WinType.tsumo, ["suuankou"]),
        (["toitoi"], 0, true, .ron, ["sanankou"]),
        (["toitoi"], 0, false, .ron, []),
        (["honroutou"], 0, false, .ron, ["toitoi"]),
        (["chiitoitsu", "honroutou"], 0, true, .ron, []),
        (["sankantsu"], 0, true, .ron, ["sanankou"]),
        (["sanshoku_doukou"], 0, true, .tsumo, ["sanankou"]),
        (["shousangen"], 3, false, .ron, ["honitsu"]),
        (["tanyao"], 0, true, .tsumo, [])
    ])
    func impliedYaku(yakuIds: [String], yakuhaiCount: Int, isMenzen: Bool, winType: WinType, expected: [String]) {
        let implied = YakuRules.impliedYaku(
            by: Set(yakuIds), yakuhaiCount: yakuhaiCount, isMenzen: isMenzen, winType: winType
        )
        #expect(implied == Set(expected))
    }

    @Test("鳴いた混一色・一気通貫・嶺上開花は、字牌の槓子があるので40符以上になる")
    func honorKanFu() {
        let fu = FuRules.minimumFu(
            yakuIds: ["honitsu", "ittsu", "rinshan"], yakuhaiCount: 0, isMenzen: false, winType: .tsumo
        )
        #expect(fu == 40)
    }
}
