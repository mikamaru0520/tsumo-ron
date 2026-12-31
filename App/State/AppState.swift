import Foundation
import TsumoRonCore

@Observable
final class AppState {
    var selectedYaku: Set<String> = []  // 選択された役のID
    var yakuhaiCount: Int = 0           // 入力された役牌の数（0-4）
    var doraCount: Int = 0              // ドラの数
    var fu: Int = 30                    // 入力された符
    var playerType: PlayerType = .nonDealer
    var winType: WinType = .ron
    var isNaki: Bool = false            // 鳴きありか

    // モーダル表示状態
    var isResultPresented: Bool = false
    var isSettingsPresented: Bool = false
    var helpTarget: HelpTarget? = nil

    // ルール設定（次回の起動時にも残す）
    var kuiTan: Bool {     // 喰いタンあり
        didSet { defaults?.set(kuiTan, forKey: Key.kuiTan) }
    }
    var kiriage: Bool {    // 切り上げ満貫
        didSet { defaults?.set(kiriage, forKey: Key.kiriage) }
    }
    var kazoe: Bool {      // 数え役満
        didSet { defaults?.set(kazoe, forKey: Key.kazoe) }
    }

    // 表示設定（次回の起動時にも残す）
    var tileDesign: TileDesign {
        didSet { defaults?.set(tileDesign.rawValue, forKey: Key.tileDesign) }
    }

    private enum Key {
        static let kuiTan = "kuiTan"
        static let kiriage = "kiriage"
        static let kazoe = "kazoe"
        static let tileDesign = "tileDesign"
    }
    private let defaults: UserDefaults?

    // 計算結果
    var calculatedScore: Score? = nil

    /// - Parameter defaults: 設定の保存先。nil なら保存しない
    init(defaults: UserDefaults? = nil) {
        self.defaults = defaults
        kuiTan = defaults?.object(forKey: Key.kuiTan) as? Bool ?? true
        kiriage = defaults?.object(forKey: Key.kiriage) as? Bool ?? false
        kazoe = defaults?.object(forKey: Key.kazoe) as? Bool ?? true
        tileDesign = defaults?.string(forKey: Key.tileDesign).flatMap(TileDesign.init) ?? .realistic
    }

    /// 選択できる符（20符は平和ツモ、25符は七対子だけなので含めない）
    static let selectableFu = [30, 40, 50, 60, 70, 80, 90, 100, 110]

    /// 役によって決まる符。決まらない場合は nil
    var fixedFu: Int? {
        if selectedYaku.contains("chiitoitsu") {
            return 25
        }
        if selectedYaku.contains("pinfu") {
            return winType == .tsumo ? 20 : 30
        }
        return nil
    }

    /// 選んだ役と和了り方で最も低くなる符
    var minimumFu: Int {
        let fu = FuRules.minimumFu(
            yakuIds: selectedYaku,
            yakuhaiCount: effectiveYakuhaiCount,
            isMenzen: !isNaki,
            winType: winType
        )
        return min(fu, Self.selectableFu.last ?? fu)
    }

    /// 今の役と和了り方で選べる符
    var availableFu: [Int] {
        Self.selectableFu.filter { $0 >= minimumFu }
    }

    /// 計算に使う符
    var effectiveFu: Int {
        fixedFu ?? max(fu, minimumFu)
    }

    /// 点数に数える役（役牌・ドラを含む）
    /// 役満があるときは、通常の役・役牌・ドラを数えない
    var countedYaku: [Yaku] {
        let definitions = YakuDefinition.ordered.filter { selectedYaku.contains($0.id) }
        var yaku = definitions.map { def in
            Yaku(
                id: def.id,
                name: def.name,
                han: isNaki ? (def.nakiHan ?? def.menzenHan) : def.menzenHan,
                isYakuman: def.isYakuman
            )
        }

        let yakuman = yaku.filter(\.isYakuman)
        if !yakuman.isEmpty {
            return yakuman
        }

        if effectiveYakuhaiCount > 0 {
            yaku.append(Yaku(id: "yakuhai", name: "役牌", han: effectiveYakuhaiCount))
        }
        if doraCount > 0 {
            yaku.append(Yaku(id: "dora", name: "ドラ", han: doraCount))
        }
        return yaku
    }

    /// 役満のため、数えなかった役・役牌・ドラがあるか
    var hasYakuIgnoredByYakuman: Bool {
        let counted = countedYaku
        guard counted.contains(where: \.isYakuman) else { return false }
        return selectedYaku.count > counted.count || effectiveYakuhaiCount > 0 || doraCount > 0
    }

    /// 点数に数える役の合計翻数
    var totalHan: Int {
        countedYaku.reduce(0) { $0 + $1.han }
    }

    /// 役が1つ以上選択されているか（役牌・ドラは除く）
    var hasYaku: Bool {
        !selectedYaku.isEmpty || yakuhaiCount > 0
    }

    /// 指定された役が選択可能かどうか
    func isSelectable(_ yakuId: String) -> Bool {
        isAvailable(yakuId) && YakuRules.conflicts(with: yakuId).isDisjoint(with: selectedYaku)
    }

    /// 選択中のほかの役を外せば選べる役かどうか（鳴き・ルール設定・役牌の条件だけを見る）
    func isAvailable(_ yakuId: String) -> Bool {
        guard let def = YakuDefinition.definitions[yakuId] else { return false }

        // 鳴きありの場合、門前専用役は選択不可
        if isNaki && def.isMenzenOnly {
            return false
        }

        // 喰いタンなしの場合、鳴いた断么九は成立しない
        if isNaki && !kuiTan && yakuId == "tanyao" {
            return false
        }

        // 一発は立直かダブル立直が必要
        if yakuId == "ippatsu" && selectedYaku.isDisjoint(with: ["riichi", "double_riichi"]) {
            return false
        }

        return yakuhaiCount == 0 || !YakuRules.conflicts(with: yakuId).contains(YakuRules.yakuhaiId)
    }

    /// 選べる役牌の数の下限（小三元を選んでいるときは2）
    var minYakuhaiCount: Int {
        selectedYaku.map(YakuRules.includedYakuhaiCount).max() ?? 0
    }

    /// 計算に使う役牌の数
    var effectiveYakuhaiCount: Int {
        max(yakuhaiCount, minYakuhaiCount)
    }

    /// 選べる役牌の数の上限（役牌と同時に成立しない役を選んでいるときは0）
    var maxYakuhaiCount: Int {
        YakuRules.conflicts(with: YakuRules.yakuhaiId).isDisjoint(with: selectedYaku) ? 4 : 0
    }

    /// リセット
    func reset() {
        selectedYaku.removeAll()
        yakuhaiCount = 0
        doraCount = 0
        fu = 30
        playerType = .nonDealer
        winType = .ron
        isNaki = false
        isResultPresented = false
        isSettingsPresented = false
        helpTarget = nil
        calculatedScore = nil
    }
}
