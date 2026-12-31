/// 符のルール（最高位戦の競技規定 第49条）
public enum FuRules {
    /// 選んだ役と和了り方で、最も低くなる符
    ///
    /// 平和（ツモ20符・ロン30符）と七対子（25符）は符が決まっているため、対象にしない。
    /// - Parameter yakuhaiCount: 役牌の翻数
    public static func minimumFu(yakuIds: Set<String>, yakuhaiCount: Int, isMenzen: Bool, winType: WinType) -> Int {
        let hasSanankou = yakuIds.contains("sanankou")

        // 字牌の刻子の数。連風牌は1つの刻子で2翻になる
        let dragons = yakuIds.contains("shousangen") ? 2 : 0
        let honors = dragons + (max(yakuhaiCount - dragons, 0) + 1) / 2

        // 必要な刻子と槓子の数
        let kans = yakuIds.contains("sankantsu") ? 3 : (yakuIds.contains("rinshan") ? 1 : 0)
        var koutsu = max(honors, kans, hasSanankou ? 3 : 0)
        if yakuIds.contains("sanshoku_doukou") {
            koutsu = max(koutsu, 3 + honors)  // 数牌の刻子3つと、字牌の刻子は別になる
        }
        if !yakuIds.isDisjoint(with: ["toitoi", "honroutou"]) {
            koutsu = 4
        }
        koutsu = min(koutsu, 4)

        // 刻子を増やしたほうが、槓子を么九牌にせずに済んで符が低くなることがあるため、すべての数を試す
        let mostKoutsu: Int
        if !yakuIds.isDisjoint(with: ["sanshoku_doujun", "ittsu"]) {
            mostKoutsu = 1  // 順子が3つ必要
        } else if yakuIds.contains("iipeikou") {
            mostKoutsu = 2  // 順子が2つ必要
        } else if isMenzen && winType == .tsumo {
            mostKoutsu = 3  // 4つとも暗刻なら四暗刻になる
        } else {
            mostKoutsu = 4
        }

        let onlyTerminals = !yakuIds.isDisjoint(with: ["honroutou", "chantai", "junchan"])
        let lowestMeldFu = (koutsu...max(koutsu, mostKoutsu)).map { count in
            // 暗刻の数。門前はすべて暗刻になるが、ロンで完成した刻子だけは明刻になる
            let concealed: Int
            if isMenzen {
                let canCompleteByRon = winType == .ron && count > max(kans, hasSanankou ? 3 : 0)
                concealed = canCompleteByRon ? count - 1 : count
            } else {
                concealed = hasSanankou ? 3 : 0
            }
            return meldFu(
                koutsu: count,
                terminals: onlyTerminals ? count : min(honors, count),
                concealed: concealed,
                kans: kans,
                isMenzen: isMenzen
            )
        }.min() ?? 0

        var extra = lowestMeldFu
        if dragons > 0 {
            extra += 2  // 役牌の雀頭
        }
        if isMenzen && extra == 0 {
            extra = 2   // 門前で待ちと部分の符がなければ平和になるため、必ず2符以上つく
        }

        let base = 20 + (winType == .tsumo ? 2 : (isMenzen ? 10 : 0))
        // 副底だけの和了は30符
        return max((base + extra + 9) / 10 * 10, 30)
    }

    /// 刻子と槓子の部分符が最も低くなる組み合わせの合計
    private static func meldFu(koutsu: Int, terminals: Int, concealed: Int, kans: Int, isMenzen: Bool) -> Int {
        guard koutsu > 0 else { return 0 }

        // koutsu 個のうち count 個を選ぶ組み合わせ（ビットで表す）
        func choices(_ count: Int) -> [Int] {
            (0..<(1 << koutsu)).filter { $0.nonzeroBitCount == count }
        }

        var lowest = Int.max
        for concealedBits in choices(concealed) {
            // 門前の槓子は暗槓だけ
            for kanBits in choices(kans) where !isMenzen || kanBits & ~concealedBits == 0 {
                for terminalBits in choices(terminals) {
                    let total = (0..<koutsu).reduce(0) { sum, index in
                        let bit = 1 << index
                        return sum + 2
                            * (terminalBits & bit != 0 ? 2 : 1)
                            * (concealedBits & bit != 0 ? 2 : 1)
                            * (kanBits & bit != 0 ? 4 : 1)
                    }
                    lowest = min(lowest, total)
                }
            }
        }
        return lowest
    }
}
