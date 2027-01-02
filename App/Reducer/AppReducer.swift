import Foundation
import TsumoRonCore

final class AppReducer {
    private let calculator = ScoreCalculator()

    //reduce
    func reduce(state: AppState, intent: AppIntent) {
        let previousYaku = state.selectedYaku
        let previousYakuhaiCount = state.yakuhaiCount
        defer {
            updateIncludedYakuhai(state: state, previousYaku: previousYaku, previousCount: previousYakuhaiCount)
            restoreAutoSwitch(state: state)
        }

        switch intent {
        case .yakuTapped(let yakuId):
            handleYakuTapped(state: state, yakuId: yakuId)

        case .yakuhaiCountChanged(let count):
            state.yakuhaiCount = max(state.minYakuhaiCount, min(state.maxYakuhaiCount, count))
            state.yakuhaiCountBeforeIncluded = nil

        case .doraCountChanged(let count):
            state.doraCount = max(0, count)

        case .fuChanged(let fu):
            guard AppState.selectableFu.contains(fu) else { return }
            state.fu = fu

        case .playerTypeChanged(let playerType):
            state.playerTypeSwitch = nil
            changePlayerType(state: state, to: playerType)

        case .winTypeChanged(let winType):
            state.winTypeSwitch = nil
            changeWinType(state: state, to: winType)

        case .nakiToggled:
            state.isNaki.toggle()
            // 鳴きありにした場合、門前専用役などを除外
            removeUnavailableYaku(state: state)
            addMenzenTsumo(state: state)

        case .kuiTanChanged(let value):
            state.kuiTan = value
            removeUnavailableYaku(state: state)

        case .kiriageChanged(let value):
            state.kiriage = value

        case .kazoeChanged(let value):
            state.kazoe = value

        case .tileDesignChanged(let design):
            state.tileDesign = design

        case .calculateTapped:
            handleCalculate(state: state)

        case .settingsTapped:
            // 他のモーダルを閉じてから開く
            state.isResultPresented = false
            state.helpTarget = nil
            state.isSettingsPresented = true

        case .helpTapped(let target):
            // 他のモーダルを閉じてから開く
            state.isResultPresented = false
            state.isSettingsPresented = false
            state.helpTarget = target

        case .modalDismissed:
            state.isResultPresented = false
            state.isSettingsPresented = false
            state.helpTarget = nil

        case .resetTapped:
            state.reset()
        }
    }

    private func handleYakuTapped(state: AppState, yakuId: String) {
        if state.selectedYaku.contains(yakuId) {
            state.selectedYaku.remove(yakuId)
            // 立直を外したら一発も外す
            removeUnavailableYaku(state: state)
            // 門前のツモには必ず付く役なので、外したらロンに戻す
            if yakuId == "tsumo" {
                state.winTypeSwitch = nil
                changeWinType(state: state, to: .ron)
            }
            return
        }

        // 自動で付いている役は、選び直せない
        guard state.isAvailable(yakuId), !state.impliedYaku.contains(yakuId) else { return }

        // 同時に成立しない役と入れ替える
        let newYaku = state.selectedYaku
            .subtracting(YakuRules.conflicts(with: yakuId))
            .union([yakuId])
        guard state.isPossible(newYaku) else { return }
        state.selectedYaku = newYaku
        removeUnavailableYaku(state: state)

        // 役に合わせてツモ/ロン・親/子を切り替える
        if let winType = YakuRules.requiredWinType(of: yakuId), winType != state.winType {
            state.winTypeSwitch = AutoSwitch(yakuId: yakuId, original: state.winType)
            state.winType = winType
        }
        if let playerType = YakuRules.requiredPlayerType(of: yakuId), playerType != state.playerType {
            state.playerTypeSwitch = AutoSwitch(yakuId: yakuId, original: state.playerType)
            state.playerType = playerType
        }
        addMenzenTsumo(state: state)
    }

    /// ツモ/ロンを切り替え、成立しなくなった役を外す
    private func changeWinType(state: AppState, to winType: WinType) {
        state.winType = winType
        state.selectedYaku = state.selectedYaku.filter {
            (YakuRules.requiredWinType(of: $0) ?? winType) == winType
        }
        addMenzenTsumo(state: state)
    }

    /// 親/子を切り替え、成立しなくなった役を外す
    private func changePlayerType(state: AppState, to playerType: PlayerType) {
        state.playerType = playerType
        state.selectedYaku = state.selectedYaku.filter {
            (YakuRules.requiredPlayerType(of: $0) ?? playerType) == playerType
        }
    }

    /// 役に合わせて切り替えたツモ/ロン・親/子を、その役が外れたら元に戻す
    private func restoreAutoSwitch(state: AppState) {
        if let record = state.winTypeSwitch, !state.selectedYaku.contains(record.yakuId) {
            // 同じ和了り方が必要な役が残っていれば、その役が外れるまで戻さない
            // （門前清自摸和は自動で付くので数えない）
            if let other = state.selectedYaku.first(where: {
                $0 != "tsumo" && YakuRules.requiredWinType(of: $0) == state.winType
            }) {
                state.winTypeSwitch = AutoSwitch(yakuId: other, original: record.original)
            } else {
                state.winTypeSwitch = nil
                changeWinType(state: state, to: record.original)
            }
        }
        if let record = state.playerTypeSwitch, !state.selectedYaku.contains(record.yakuId) {
            state.playerTypeSwitch = nil
            changePlayerType(state: state, to: record.original)
        }
    }

    /// 小三元を外したら、小三元に含まれていた役牌の数も外す
    private func updateIncludedYakuhai(state: AppState, previousYaku: Set<String>, previousCount: Int) {
        func included(_ yakuIds: Set<String>) -> Int {
            yakuIds.map(YakuRules.includedYakuhaiCount).max() ?? 0
        }
        let before = included(previousYaku)
        let after = included(state.selectedYaku)
        if before == 0 && after > 0 {
            state.yakuhaiCountBeforeIncluded = previousCount
        } else if before > 0 && after == 0 {
            state.yakuhaiCount = state.yakuhaiCountBeforeIncluded ?? max(state.yakuhaiCount - before, 0)
            state.yakuhaiCountBeforeIncluded = nil
        }
    }

    /// 門前でツモなら、門前清自摸和を選ぶ
    private func addMenzenTsumo(state: AppState) {
        if state.winType == .tsumo && !state.isNaki {
            state.selectedYaku.insert("tsumo")
        }
    }

    /// 条件を満たさなくなった役を外す
    private func removeUnavailableYaku(state: AppState) {
        state.selectedYaku = state.selectedYaku.filter { state.isAvailable($0) }
    }

    private func handleCalculate(state: AppState) {
        let hand = Hand(
            yaku: state.countedYaku,
            fu: state.effectiveFu,
            playerType: state.playerType,
            winType: state.winType
        )

        state.calculatedScore = calculator.calculate(hand: hand, kiriageMangan: state.kiriage, kazoeYakuman: state.kazoe)

        // 他のモーダルを閉じてから開く
        state.isSettingsPresented = false
        state.helpTarget = nil
        state.isResultPresented = true
    }
}
