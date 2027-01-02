import Foundation
import Testing
@testable import TsumoRon
import TsumoRonCore

@Suite("Reducer のテスト")
struct ReducerTests {
    let reducer = AppReducer()

    @Test("役のトグル")
    func yakuToggle() {
        let state = AppState()

        // 役を選択
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        #expect(state.selectedYaku.contains("tanyao"))

        // 再度選択で解除
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        #expect(!state.selectedYaku.contains("tanyao"))
    }

    @Test("鳴きトグルで門前専用役が除外される")
    func nakiToggleRemovesMenzenOnlyYaku() {
        let state = AppState()

        // 平和（門前専用）を選択
        reducer.reduce(state: state, intent: .yakuTapped("pinfu"))
        #expect(state.selectedYaku.contains("pinfu"))

        // 鳴きありにする
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.isNaki)
        #expect(!state.selectedYaku.contains("pinfu"))
    }

    @Test("門前専用役は鳴きありの時選択不可")
    func menzenOnlyYakuNotSelectableWhenNaki() {
        let state = AppState()
        state.isNaki = true

        // 平和は選択できない
        #expect(!state.isSelectable("pinfu"))

        // タンヤオは選択できる
        #expect(state.isSelectable("tanyao"))
    }

    @Test("平和と七対子は同時に選択不可")
    func pinfuAndChiitoitsuMutuallyExclusive() {
        let state = AppState()

        // 平和を選択
        reducer.reduce(state: state, intent: .yakuTapped("pinfu"))
        #expect(state.selectedYaku.contains("pinfu"))

        // 七対子を選択すると平和が解除される
        reducer.reduce(state: state, intent: .yakuTapped("chiitoitsu"))
        #expect(state.selectedYaku.contains("chiitoitsu"))
        #expect(!state.selectedYaku.contains("pinfu"))
    }

    @Test("一盃口と二盃口は同時に選択不可")
    func iipeikouAndRyanpeikouMutuallyExclusive() {
        let state = AppState()

        // 一盃口を選択
        reducer.reduce(state: state, intent: .yakuTapped("iipeikou"))
        #expect(state.selectedYaku.contains("iipeikou"))

        // 二盃口を選択すると一盃口が解除される
        reducer.reduce(state: state, intent: .yakuTapped("ryanpeikou"))
        #expect(state.selectedYaku.contains("ryanpeikou"))
        #expect(!state.selectedYaku.contains("iipeikou"))
    }

    @Test("役牌の数を変更")
    func changeYakuhaiCount() {
        let state = AppState()

        reducer.reduce(state: state, intent: .yakuhaiCountChanged(2))
        #expect(state.yakuhaiCount == 2)

        // 範囲外は制限される
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(-1))
        #expect(state.yakuhaiCount == 0)

        reducer.reduce(state: state, intent: .yakuhaiCountChanged(5))
        #expect(state.yakuhaiCount == 4)
    }

    @Test("ドラの数を変更")
    func changeDoraCount() {
        let state = AppState()

        reducer.reduce(state: state, intent: .doraCountChanged(3))
        #expect(state.doraCount == 3)

        // マイナスは0に制限
        reducer.reduce(state: state, intent: .doraCountChanged(-1))
        #expect(state.doraCount == 0)
    }

    @Test("符を変更")
    func changeFu() {
        let state = AppState()

        reducer.reduce(state: state, intent: .fuChanged(40))
        #expect(state.fu == 40)
    }

    @Test("親/子を変更")
    func changePlayerType() {
        let state = AppState()

        reducer.reduce(state: state, intent: .playerTypeChanged(.dealer))
        #expect(state.playerType == .dealer)

        reducer.reduce(state: state, intent: .playerTypeChanged(.nonDealer))
        #expect(state.playerType == .nonDealer)
    }

    @Test("ツモ/ロンを変更")
    func changeWinType() {
        let state = AppState()

        reducer.reduce(state: state, intent: .winTypeChanged(.tsumo))
        #expect(state.winType == .tsumo)

        reducer.reduce(state: state, intent: .winTypeChanged(.ron))
        #expect(state.winType == .ron)
    }

    @Test("計算ボタンで結果が計算される")
    func calculateScore() {
        let state = AppState()

        // タンヤオを選択
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .calculateTapped)

        #expect(state.isResultPresented)
        #expect(state.calculatedScore != nil)
        #expect(state.calculatedScore?.hand.totalHan == 1)
    }

    @Test("役牌とドラを含めて計算")
    func calculateWithYakuhaiAndDora() {
        let state = AppState()

        reducer.reduce(state: state, intent: .yakuTapped("riichi"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(1))
        reducer.reduce(state: state, intent: .doraCountChanged(2))
        reducer.reduce(state: state, intent: .calculateTapped)

        #expect(state.calculatedScore?.hand.totalHan == 4)  // 1 + 1 + 2
    }

    @Test("モーダルを閉じる")
    func dismissModal() {
        let state = AppState()
        state.isResultPresented = true
        state.isSettingsPresented = true
        state.helpTarget = .yaku("tanyao")

        reducer.reduce(state: state, intent: .modalDismissed)
        #expect(!state.isResultPresented)
        #expect(!state.isSettingsPresented)
        #expect(state.helpTarget == nil)
    }

    @Test("ヘルプモーダルを開く・閉じる")
    func helpModal() {
        let state = AppState()

        // ヘルプを開く
        reducer.reduce(state: state, intent: .helpTapped(.yaku("tanyao")))
        #expect(state.helpTarget == .yaku("tanyao"))

        // ヘルプを閉じる
        reducer.reduce(state: state, intent: .modalDismissed)
        #expect(state.helpTarget == nil)
    }

    @Test("設定モーダルを開く・閉じる")
    func settingsModal() {
        let state = AppState()

        // 設定モーダルを開く
        reducer.reduce(state: state, intent: .settingsTapped)
        #expect(state.isSettingsPresented)

        // 設定モーダルを閉じる
        reducer.reduce(state: state, intent: .modalDismissed)
        #expect(!state.isSettingsPresented)
    }

    @Test("リセット")
    func reset() {
        let state = AppState()

        // 状態を変更
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(2))
        reducer.reduce(state: state, intent: .doraCountChanged(1))
        reducer.reduce(state: state, intent: .fuChanged(40))
        reducer.reduce(state: state, intent: .nakiToggled)

        // リセット
        reducer.reduce(state: state, intent: .resetTapped)

        #expect(state.selectedYaku.isEmpty)
        #expect(state.yakuhaiCount == 0)
        #expect(state.doraCount == 0)
        #expect(state.fu == 30)
        #expect(!state.isNaki)
        #expect(!state.isResultPresented)
        #expect(!state.isSettingsPresented)
        #expect(state.helpTarget == nil)
    }

    @Test("翻数の合計計算")
    func totalHanCalculation() {
        let state = AppState()

        // 立直（1翻）+ 役牌（2翻）+ ドラ（3翻）
        reducer.reduce(state: state, intent: .yakuTapped("riichi"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(2))
        reducer.reduce(state: state, intent: .doraCountChanged(3))

        #expect(state.totalHan == 6)
    }

    @Test("鳴き時の翻数計算")
    func nakiHanCalculation() {
        let state = AppState()

        // 三色同順（門前2翻、鳴き1翻）
        reducer.reduce(state: state, intent: .yakuTapped("sanshoku_doujun"))

        // 門前
        #expect(state.totalHan == 2)

        // 鳴きあり
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.totalHan == 1)
    }

    @Test("モーダルの排他制御: 計算モーダルを開くと他のモーダルが閉じる")
    func modalExclusivityCalculate() {
        let state = AppState()

        // ヘルプと設定を開く
        state.isSettingsPresented = true
        state.helpTarget = .yaku("tanyao")

        // タンヤオを選択して計算
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .calculateTapped)

        // 計算モーダルだけが開いている
        #expect(state.isResultPresented)
        #expect(!state.isSettingsPresented)
        #expect(state.helpTarget == nil)
    }

    @Test("モーダルの排他制御: 設定モーダルを開くと他のモーダルが閉じる")
    func modalExclusivitySettings() {
        let state = AppState()

        // 結果とヘルプを開く
        state.isResultPresented = true
        state.helpTarget = .yaku("tanyao")

        // 設定を開く
        reducer.reduce(state: state, intent: .settingsTapped)

        // 設定モーダルだけが開いている
        #expect(state.isSettingsPresented)
        #expect(!state.isResultPresented)
        #expect(state.helpTarget == nil)
    }

    @Test("モーダルの排他制御: ヘルプモーダルを開くと他のモーダルが閉じる")
    func modalExclusivityHelp() {
        let state = AppState()

        // 結果と設定を開く
        state.isResultPresented = true
        state.isSettingsPresented = true

        // ヘルプを開く
        reducer.reduce(state: state, intent: .helpTapped(.yaku("tanyao")))

        // ヘルプモーダルだけが開いている
        #expect(state.helpTarget == .yaku("tanyao"))
        #expect(!state.isResultPresented)
        #expect(!state.isSettingsPresented)
    }

    @Test("役牌ヘルプを開く")
    func yakuhaiHelp() {
        let state = AppState()

        reducer.reduce(state: state, intent: .helpTapped(.yakuhai))
        #expect(state.helpTarget == .yakuhai)
    }

    @Test("設定を変更")
    func settingsChange() {
        let state = AppState()

        // 初期値確認
        #expect(state.kuiTan == true)
        #expect(state.kiriage == false)
        #expect(state.kazoe == true)

        // 設定を変更
        reducer.reduce(state: state, intent: .kuiTanChanged(false))
        #expect(state.kuiTan == false)

        reducer.reduce(state: state, intent: .kiriageChanged(true))
        #expect(state.kiriage == true)

        reducer.reduce(state: state, intent: .kazoeChanged(false))
        #expect(state.kazoe == false)
    }

    // MARK: - 符・役満・複合の制約

    private func calculate(_ yaku: [String], _ intents: [AppIntent] = []) -> AppState {
        let state = AppState()
        for intent in intents {
            reducer.reduce(state: state, intent: intent)
        }
        for id in yaku {
            reducer.reduce(state: state, intent: .yakuTapped(id))
        }
        reducer.reduce(state: state, intent: .calculateTapped)
        return state
    }

    @Test("七対子は選んだ符に関係なく25符になる")
    func chiitoitsuFuIsFixed() {
        let state = calculate(["chiitoitsu"], [.fuChanged(110)])
        #expect(state.calculatedScore?.hand.fu == 25)
        #expect(state.calculatedScore?.payment.totalPoints == 1600)

        // 七対子を外すと、選んでいた符に戻る
        reducer.reduce(state: state, intent: .yakuTapped("chiitoitsu"))
        #expect(state.effectiveFu == 110)
    }

    @Test("平和はツモなら20符、ロンなら30符になる")
    func pinfuFuIsFixed() {
        let tsumo = calculate(["pinfu"], [.fuChanged(40), .winTypeChanged(.tsumo)])
        #expect(tsumo.calculatedScore?.hand.fu == 20)
        #expect(tsumo.calculatedScore?.payment.totalPoints == 1500)  // 400/700

        let ron = calculate(["pinfu"], [.fuChanged(40)])
        #expect(ron.calculatedScore?.hand.fu == 30)
        #expect(ron.calculatedScore?.payment.totalPoints == 1000)
    }

    @Test("20符と25符は手動で選べない")
    func fu20And25NotSelectable() {
        let state = AppState()
        reducer.reduce(state: state, intent: .fuChanged(20))
        #expect(state.fu == 30)
        reducer.reduce(state: state, intent: .fuChanged(25))
        #expect(state.fu == 30)
    }

    @Test("切り上げ満貫の設定が計算に反映される")
    func kiriageSettingAffectsScore() {
        let off = calculate(["honitsu", "pinfu"])
        #expect(off.calculatedScore?.payment.totalPoints == 7700)

        let on = calculate(["honitsu", "pinfu"], [.kiriageChanged(true)])
        #expect(on.calculatedScore?.payment.totalPoints == 8000)
    }

    @Test("役満を選ぶと通常の役・役牌・ドラは数えない")
    func yakumanExcludesOthers() {
        let state = calculate(["kokushi", "riichi"], [.doraCountChanged(12), .yakuhaiCountChanged(1)])
        #expect(state.totalHan == 13)
        #expect(state.calculatedScore?.hand.yaku.map(\.id) == ["kokushi"])
        #expect(state.calculatedScore?.payment.totalPoints == 32000)
    }

    @Test("海底摸月・河底撈魚・嶺上開花・搶槓は鳴いても選べる", arguments: ["haitei", "houtei", "rinshan", "chankan"])
    func situationalYakuSelectableWhenNaki(id: String) {
        let state = calculate([id])
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.selectedYaku == [id])
        #expect(state.isSelectable(id))
        #expect(state.totalHan == 1)
    }

    @Test("立直とダブル立直は同時に選択不可")
    func riichiAndDoubleRiichiMutuallyExclusive() {
        let state = calculate(["riichi"])
        #expect(!state.isSelectable("double_riichi"))

        reducer.reduce(state: state, intent: .yakuTapped("double_riichi"))
        #expect(state.selectedYaku == ["double_riichi"])
        #expect(!state.isSelectable("riichi"))
    }

    @Test("牌のデザインは最初は本物風で、変更は次回の起動時にも残る")
    func tileDesignIsSaved() throws {
        let suiteName = "ReducerTests.tileDesignIsSaved"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = AppState(defaults: defaults)
        #expect(state.tileDesign == .realistic)

        reducer.reduce(state: state, intent: .tileDesignChanged(.number))
        #expect(state.tileDesign == .number)
        #expect(AppState(defaults: defaults).tileDesign == .number)
    }

    @Test("リセットしても牌のデザインは変わらない")
    func resetKeepsTileDesign() throws {
        let suiteName = "ReducerTests.resetKeepsTileDesign"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = AppState(defaults: defaults)
        reducer.reduce(state: state, intent: .tileDesignChanged(.number))
        reducer.reduce(state: state, intent: .resetTapped)
        #expect(state.tileDesign == .number)
    }

    @Test("なくなったデザインが保存されていたら、本物風に戻る")
    func removedTileDesignFallsBack() throws {
        let suiteName = "ReducerTests.removedTileDesignFallsBack"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set("penguin", forKey: "tileDesign")
        #expect(AppState(defaults: defaults).tileDesign == .realistic)
    }

    // MARK: - 役の組み合わせ

    @Test("ツモだけ・ロンだけの役を選ぶと、ツモ/ロンが切り替わる", arguments: [
        ("tsumo", WinType.tsumo), ("haitei", .tsumo), ("rinshan", .tsumo), ("tenhou", .tsumo), ("chiihou", .tsumo),
        ("houtei", .ron), ("chankan", .ron)
    ])
    func yakuDecidesWinType(id: String, winType: WinType) {
        let state = AppState()
        state.winType = winType == .tsumo ? .ron : .tsumo
        reducer.reduce(state: state, intent: .yakuTapped(id))
        #expect(state.winType == winType)

        // 反対に切り替えると役が外れる
        reducer.reduce(state: state, intent: .winTypeChanged(winType == .tsumo ? .ron : .tsumo))
        #expect(!state.selectedYaku.contains(id))
    }

    @Test("立直・平和・門前清自摸和は、ツモ/ロンを触らなくてもツモの2700点になる")
    func menzenTsumoScoresAsTsumo() {
        let state = calculate(["riichi", "pinfu", "tsumo"])
        #expect(state.calculatedScore?.payment.totalPoints == 2700)
    }

    @Test("天和は親、地和は子に切り替わる")
    func yakuDecidesPlayerType() {
        let state = calculate(["tenhou"])
        #expect(state.playerType == .dealer)
        #expect(state.calculatedScore?.payment.totalPoints == 48000)

        reducer.reduce(state: state, intent: .yakuTapped("chiihou"))
        #expect(state.selectedYaku == ["chiihou", "tsumo"])
        #expect(state.playerType == .nonDealer)

        reducer.reduce(state: state, intent: .playerTypeChanged(.dealer))
        #expect(!state.selectedYaku.contains("chiihou"))
    }

    @Test("喰いタンなしでは、鳴いた断么九を選べない")
    func kuiTanOffDisablesOpenTanyao() {
        // 選んだあとに設定を変えても、鳴いても外れる
        let state = calculate(["tanyao"], [.nakiToggled])
        reducer.reduce(state: state, intent: .kuiTanChanged(false))
        #expect(state.selectedYaku.isEmpty)
        #expect(!state.isSelectable("tanyao"))

        // 門前なら選べる
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.isSelectable("tanyao"))
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.selectedYaku.isEmpty)
    }

    @Test("数え役満なしでは、13翻以上も三倍満になる")
    func kazoeSettingAffectsScore() {
        let off = calculate(["chinitsu"], [.kazoeChanged(false), .doraCountChanged(7)])
        #expect(off.calculatedScore?.payment.totalPoints == 24000)

        let on = calculate(["chinitsu"], [.doraCountChanged(7)])
        #expect(on.calculatedScore?.payment.totalPoints == 32000)
    }

    @Test("一発は立直かダブル立直が必要")
    func ippatsuNeedsRiichi() {
        let state = AppState()
        #expect(!state.isSelectable("ippatsu"))
        reducer.reduce(state: state, intent: .yakuTapped("ippatsu"))
        #expect(state.selectedYaku.isEmpty)

        reducer.reduce(state: state, intent: .yakuTapped("riichi"))
        reducer.reduce(state: state, intent: .yakuTapped("ippatsu"))
        #expect(state.selectedYaku == ["riichi", "ippatsu"])

        // ダブル立直と入れ替えても一発は残り、立直を外すと一発も外れる
        reducer.reduce(state: state, intent: .yakuTapped("double_riichi"))
        #expect(state.selectedYaku == ["double_riichi", "ippatsu"])
        reducer.reduce(state: state, intent: .yakuTapped("double_riichi"))
        #expect(state.selectedYaku.isEmpty)
    }

    @Test("役牌と同時に成立しない役は、片方しか選べない")
    func yakuhaiConflicts() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(1))
        #expect(state.yakuhaiCount == 0)

        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(1))
        #expect(state.yakuhaiCount == 1)
        #expect(!state.isSelectable("tanyao"))
        reducer.reduce(state: state, intent: .yakuTapped("tanyao"))
        #expect(state.selectedYaku.isEmpty)
    }

    @Test("ルール設定は次回の起動時にも残る")
    func ruleSettingsAreSaved() throws {
        let suiteName = "ReducerTests.ruleSettingsAreSaved"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let state = AppState(defaults: defaults)
        #expect(state.kuiTan && !state.kiriage && state.kazoe)

        reducer.reduce(state: state, intent: .kuiTanChanged(false))
        reducer.reduce(state: state, intent: .kiriageChanged(true))
        reducer.reduce(state: state, intent: .kazoeChanged(false))
        reducer.reduce(state: state, intent: .resetTapped)

        let next = AppState(defaults: defaults)
        #expect(!next.kuiTan && next.kiriage && !next.kazoe)
    }

    @Test("内訳は画面と同じ順番で並ぶ")
    func countedYakuFollowsDisplayOrder() {
        let state = calculate(["pinfu", "tsumo", "riichi"], [.doraCountChanged(1)])
        #expect(state.countedYaku.map(\.id) == ["riichi", "tsumo", "pinfu", "dora"])
    }

    @Test("門前でツモなら、門前清自摸和が自動で付く")
    func menzenTsumoIsAutomatic() {
        // 立直・平和を選んでツモに切り替えるだけ
        let state = calculate(["riichi", "pinfu"])
        reducer.reduce(state: state, intent: .winTypeChanged(.tsumo))
        reducer.reduce(state: state, intent: .calculateTapped)
        #expect(state.calculatedScore?.payment.totalPoints == 2700)

        // 海底摸月を選んでツモになった場合も付く
        #expect(calculate(["haitei"]).selectedYaku == ["haitei", "tsumo"])

        // 鳴くと外れ、門前に戻すとまた付く
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(!state.selectedYaku.contains("tsumo"))
        reducer.reduce(state: state, intent: .nakiToggled)
        #expect(state.selectedYaku == ["tsumo"])
    }

    @Test("門前清自摸和を外すと、ロンに戻りツモの役も外れる")
    func removingMenzenTsumoReturnsToRon() {
        let state = calculate(["riichi", "haitei"])
        #expect(state.winType == .tsumo)
        reducer.reduce(state: state, intent: .yakuTapped("tsumo"))
        #expect(state.winType == .ron)
        #expect(state.selectedYaku == ["riichi"])
    }

    @Test("小三元には役牌2翻が自動で付く")
    func shousangenIncludesYakuhai() {
        let state = calculate(["shousangen"])
        #expect(state.totalHan == 4)

        // 2より減らせず、風牌の分は増やせる
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(1))
        #expect(state.effectiveYakuhaiCount == 2)
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(3))
        // 残りは1面子だけなので、混一色（3翻）も必ず付く
        #expect(state.totalHan == 8)

        // すでに役牌2つを入れていても、二重には足さない
        let entered = calculate(["shousangen"], [.yakuhaiCountChanged(2)])
        #expect(entered.totalHan == 4)
    }

    @Test("小三元を外すと、自動で付いた役牌も外れる")
    func removingShousangenRemovesYakuhai() {
        let state = calculate(["shousangen"])
        reducer.reduce(state: state, intent: .yakuTapped("shousangen"))
        #expect(state.effectiveYakuhaiCount == 0)
        #expect(!state.hasYaku)
    }

    @Test("門前ロンは40符以上になり、30符は選べない")
    func menzenRonNeeds40Fu() {
        let state = calculate(["riichi"])
        #expect(state.calculatedScore?.hand.fu == 40)
        #expect(state.calculatedScore?.payment.totalPoints == 1300)
        #expect(state.availableFu.first == 40)

        // 鳴くと30符に戻る
        let open = calculate(["tanyao"], [.nakiToggled])
        #expect(open.calculatedScore?.hand.fu == 30)
        #expect(open.availableFu.first == 30)
    }

    @Test("最低より高い符を選んでいれば、その符で計算する")
    func higherFuIsKept() {
        let state = calculate(["riichi"], [.fuChanged(60)])
        #expect(state.calculatedScore?.hand.fu == 60)
    }

    @Test("大四喜は役満1つ分になる")
    func daisuushiiIsSingleYakuman() {
        #expect(calculate(["daisuushii"]).calculatedScore?.payment.totalPoints == 32000)
        #expect(calculate(["daisuushii", "tsuuiisou"]).calculatedScore?.payment.totalPoints == 64000)
    }

    @Test("役満のため数えなかった役やドラがあるかが分かる")
    func ignoredYakuIsReported() {
        #expect(!calculate(["kokushi"]).hasYakuIgnoredByYakuman)
        #expect(!calculate(["daisangen", "tsuuiisou"]).hasYakuIgnoredByYakuman)
        #expect(calculate(["kokushi", "riichi"]).hasYakuIgnoredByYakuman)
        #expect(calculate(["kokushi"], [.doraCountChanged(1)]).hasYakuIgnoredByYakuman)
        // 役満でなければ、すべて数える
        #expect(!calculate(["riichi"], [.doraCountChanged(1)]).hasYakuIgnoredByYakuman)
    }

    /// 操作を順に行い、計算した点数を返す
    private func score(_ intents: [AppIntent]) -> Int? {
        let state = AppState()
        for intent in intents + [.calculateTapped] {
            reducer.reduce(state: state, intent: intent)
        }
        return state.calculatedScore?.payment.totalPoints
    }

    @Test("必ず一緒に付く役も点数に数える")
    func impliedYakuAreCounted() {
        // 門前の対々和は、ツモなら四暗刻、ロンなら三暗刻も付く
        #expect(score([.yakuTapped("toitoi"), .winTypeChanged(.tsumo)]) == 32000)
        #expect(score([.yakuTapped("toitoi")]) == 8000)
        // 鳴いた混老頭は対々和も付く
        #expect(score([.nakiToggled, .yakuTapped("honroutou")]) == 8000)
        // 鳴いて役牌4翻なら、刻子が3つあるので40符以上になる
        #expect(score([.nakiToggled, .yakuhaiCountChanged(4)]) == 8000)
    }

    @Test("自動で付いた役は外せず、元の役を外すと一緒に外れる")
    func impliedYakuFollowsSource() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("toitoi"))
        #expect(state.impliedYaku == ["sanankou"])

        reducer.reduce(state: state, intent: .yakuTapped("sanankou"))
        #expect(state.selectedYaku == ["toitoi"])

        reducer.reduce(state: state, intent: .yakuTapped("toitoi"))
        #expect(state.effectiveYaku.isEmpty)
    }

    @Test("混老頭を選んでいても、七対子を選べる")
    func honroutouWithChiitoitsu() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("honroutou"))
        #expect(state.isSelectable("chiitoitsu"))
        reducer.reduce(state: state, intent: .yakuTapped("chiitoitsu"))
        #expect(state.effectiveYaku == ["honroutou", "chiitoitsu"])
    }

    @Test("役牌の数が多いと、面子が足りない役は選べない")
    func yakuhaiCountLimitsYaku() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(4))
        #expect(!state.isSelectable("sanshoku_doujun"))
        reducer.reduce(state: state, intent: .yakuTapped("sanshoku_doujun"))
        #expect(state.selectedYaku.isEmpty)

        reducer.reduce(state: state, intent: .yakuhaiCountChanged(2))
        reducer.reduce(state: state, intent: .yakuTapped("sanshoku_doujun"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(4))
        #expect(state.yakuhaiCount == 2)
    }

    @Test("3つそろうと成立しない役は、3つ目を選べない")
    func impossibleTripleIsNotSelectable() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("sanankou"))
        reducer.reduce(state: state, intent: .yakuTapped("junchan"))
        #expect(!state.isSelectable("chinitsu"))
    }

    @Test("役を外すと、自動で切り替わった親/子・ツモ/ロンが元に戻る")
    func autoSwitchIsRestored() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("tenhou"))
        #expect(state.playerType == .dealer && state.winType == .tsumo)
        reducer.reduce(state: state, intent: .yakuTapped("tenhou"))
        #expect(state.playerType == .nonDealer && state.winType == .ron)
        #expect(state.selectedYaku.isEmpty)
    }

    @Test("自分で選び直した親/子・ツモ/ロンは、役を外しても変わらない")
    func explicitChoiceIsKept() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("haitei"))
        reducer.reduce(state: state, intent: .winTypeChanged(.tsumo))
        reducer.reduce(state: state, intent: .yakuTapped("haitei"))
        #expect(state.winType == .tsumo)
    }

    @Test("小三元を外すと、小三元の分の役牌も外れる")
    func shousangenYakuhaiIsRemoved() {
        let state = AppState()
        reducer.reduce(state: state, intent: .yakuTapped("shousangen"))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(3))
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(2))
        reducer.reduce(state: state, intent: .yakuTapped("shousangen"))
        #expect(state.effectiveYakuhaiCount == 0)

        // 先に選んでいた役牌は残る
        reducer.reduce(state: state, intent: .yakuhaiCountChanged(1))
        reducer.reduce(state: state, intent: .yakuTapped("shousangen"))
        reducer.reduce(state: state, intent: .yakuTapped("shousangen"))
        #expect(state.effectiveYakuhaiCount == 1)
    }
}
