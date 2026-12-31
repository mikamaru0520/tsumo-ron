import Foundation
import TsumoRonCore

final class AppReducer {
    private let calculator = ScoreCalculator()

    //reduce
    func reduce(state: AppState, intent: AppIntent) {
        switch intent {
        case .yakuTapped(let yakuId):
            handleYakuTapped(state: state, yakuId: yakuId)

        case .yakuhaiCountChanged(let count):
            state.yakuhaiCount = max(state.minYakuhaiCount, min(state.maxYakuhaiCount, count))

        case .doraCountChanged(let count):
            state.doraCount = max(0, count)

        case .fuChanged(let fu):
            guard AppState.selectableFu.contains(fu) else { return }
            state.fu = fu

        case .playerTypeChanged(let playerType):
            state.playerType = playerType
            // 親だけ・子だけの役を外す
            state.selectedYaku = state.selectedYaku.filter {
                (YakuRules.requiredPlayerType(of: $0) ?? playerType) == playerType
            }

        case .winTypeChanged(let winType):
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
                changeWinType(state: state, to: .ron)
            }
            return
        }

        guard state.isAvailable(yakuId) else { return }

        // 同時に成立しない役と入れ替える
        state.selectedYaku.subtract(YakuRules.conflicts(with: yakuId))
        state.selectedYaku.insert(yakuId)
        removeUnavailableYaku(state: state)

        // 役に合わせてツモ/ロン・親/子を切り替える
        if let winType = YakuRules.requiredWinType(of: yakuId) {
            state.winType = winType
        }
        if let playerType = YakuRules.requiredPlayerType(of: yakuId) {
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
