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
}
