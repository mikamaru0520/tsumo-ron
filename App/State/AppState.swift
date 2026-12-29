import Foundation
import TsumoRonCore

@Observable
final class AppState {
    var selectedYaku: Set<String> = []  // 選択された役のID
    var yakuhaiCount: Int = 0           // 役牌の数（0-4）
    var doraCount: Int = 0              // ドラの数
    var fu: Int = 30
    var playerType: PlayerType = .nonDealer
    var winType: WinType = .ron
    var isNaki: Bool = false            // 鳴きありか

    // モーダル表示状態
    var isResultPresented: Bool = false
    var isSettingsPresented: Bool = false
    var helpTarget: HelpTarget? = nil

    // ルール設定
    var kuiTan: Bool = true     // 喰いタンあり
    var kiriage: Bool = false   // 切り上げ満貫
    var kazoe: Bool = true      // 数え役満

    // 表示設定（次回の起動時にも残す）
    var tileDesign: TileDesign {
        didSet { defaults.set(tileDesign.rawValue, forKey: Self.tileDesignKey) }
    }
    private static let tileDesignKey = "tileDesign"
    private let defaults: UserDefaults

    // 計算結果
    var calculatedScore: Score? = nil

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        tileDesign = defaults.string(forKey: Self.tileDesignKey).flatMap(TileDesign.init) ?? .realistic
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

    /// 計算に使う符
    var effectiveFu: Int {
        fixedFu ?? fu
    }

    /// 点数に数える役（役牌・ドラを含む）
    /// 役満があるときは、通常の役・役牌・ドラを数えない
    var countedYaku: [Yaku] {
        let definitions = selectedYaku.sorted().compactMap { YakuDefinition.definitions[$0] }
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

        if yakuhaiCount > 0 {
            yaku.append(Yaku(id: "yakuhai", name: "役牌", han: yakuhaiCount))
        }
        if doraCount > 0 {
            yaku.append(Yaku(id: "dora", name: "ドラ", han: doraCount))
        }
        return yaku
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
        guard let def = YakuDefinition.definitions[yakuId] else { return false }

        // 鳴きありの場合、門前専用役は選択不可
        if isNaki && def.isMenzenOnly {
            return false
        }

        // 平和と七対子は同時に選択不可
        if yakuId == "pinfu" && selectedYaku.contains("chiitoitsu") {
            return false
        }
        if yakuId == "chiitoitsu" && selectedYaku.contains("pinfu") {
            return false
        }

        // 一盃口と二盃口は同時に選択不可（二盃口が優先）
        if yakuId == "iipeikou" && selectedYaku.contains("ryanpeikou") {
            return false
        }
        if yakuId == "ryanpeikou" && selectedYaku.contains("iipeikou") {
            return false
        }

        // チャンタと純チャンは同時に選択不可
        if yakuId == "chantai" && selectedYaku.contains("junchan") {
            return false
        }
        if yakuId == "junchan" && selectedYaku.contains("chantai") {
            return false
        }

        // 立直とダブル立直は同時に選択不可
        if yakuId == "riichi" && selectedYaku.contains("double_riichi") {
            return false
        }
        if yakuId == "double_riichi" && selectedYaku.contains("riichi") {
            return false
        }

        // 混一色と清一色は同時に選択不可
        if yakuId == "honitsu" && selectedYaku.contains("chinitsu") {
            return false
        }
        if yakuId == "chinitsu" && selectedYaku.contains("honitsu") {
            return false
        }

        return true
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
