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
            state.yakuhaiCount = max(0, min(4, count))

        case .doraCountChanged(let count):
            state.doraCount = max(0, count)

        case .fuChanged(let fu):
            guard AppState.selectableFu.contains(fu) else { return }
            state.fu = fu

        case .playerTypeChanged(let playerType):
            state.playerType = playerType

        case .winTypeChanged(let winType):
            state.winType = winType

        case .nakiToggled:
            state.isNaki.toggle()
            // 鳴きありにした場合、門前専用役を除外
            if state.isNaki {
                state.selectedYaku = state.selectedYaku.filter { yakuId in
                    if let def = YakuDefinition.definitions[yakuId] {
                        return !def.isMenzenOnly
                    }
                    return false
                }
            }

        case .kuiTanChanged(let value):
            state.kuiTan = value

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
        } else {
            // 相反する役を先に削除
            removeConflictingYaku(state: state, newYakuId: yakuId)

            // その後で選択可能かチェック（鳴きあり時の門前専用役など）
            if state.isSelectable(yakuId) {
                state.selectedYaku.insert(yakuId)
            }
        }
    }

    private func removeConflictingYaku(state: AppState, newYakuId: String) {
        switch newYakuId {
        case "pinfu":
            state.selectedYaku.remove("chiitoitsu")
        case "chiitoitsu":
            state.selectedYaku.remove("pinfu")
        case "ryanpeikou":
            state.selectedYaku.remove("iipeikou")
        case "iipeikou":
            state.selectedYaku.remove("ryanpeikou")
        case "junchan":
            state.selectedYaku.remove("chantai")
        case "chantai":
            state.selectedYaku.remove("junchan")
        case "chinitsu":
            state.selectedYaku.remove("honitsu")
        case "honitsu":
            state.selectedYaku.remove("chinitsu")
        case "riichi":
            state.selectedYaku.remove("double_riichi")
        case "double_riichi":
            state.selectedYaku.remove("riichi")
        default:
            break
        }
    }

    private func handleCalculate(state: AppState) {
        let hand = Hand(
            yaku: state.countedYaku,
            fu: state.effectiveFu,
            playerType: state.playerType,
            winType: state.winType
        )

        state.calculatedScore = calculator.calculate(hand: hand, kiriageMangan: state.kiriage)

        // 他のモーダルを閉じてから開く
        state.isSettingsPresented = false
        state.helpTarget = nil
        state.isResultPresented = true
    }
}
