import SwiftUI
import TsumoRonCore

struct ContentView: View {
    @State private var state = AppState(defaults: .standard)
    private let reducer = AppReducer()

    var body: some View {
        ZStack {
            // 背景 - Aqua + ぼかし円
            backgroundView

            // メインコンテンツ
            VStack(spacing: 0) {
                // カスタムツールバー
                customToolbar

                // スクロール可能なコンテンツ
                ScrollView {
                    VStack(spacing: Space.large) {
                        // 役のセクション
                        ForEach(YakuDefinition.groupedByHan, id: \.han) { group in
                            yakuSection(han: group.han, yaku: group.yaku)
                        }

                        // その他セクション
                        otherSection
                    }
                    .padding(Space.medium)
                    .padding(.bottom, 104)
                }
            }

            // 計算ボタン（浮遊）
            VStack {
                Spacer()
                calculateButton
                    .padding(.horizontal, Space.medium)
                    .padding(.bottom, Space.medium)
                    // 結果モーダルの下からはみ出して見えるため隠す
                    .opacity(state.isResultPresented ? 0 : 1)
            }
        }
        .sensoryFeedback(.selection, trigger: state.helpTarget != nil)
        .overlay {
            // モーダル
            ZStack {
                if state.isResultPresented, let score = state.calculatedScore {
                    ModalOverlay {
                        ResultModal(
                            score: score,
                            hasIgnoredYaku: state.hasYakuIgnoredByYakuman,
                            onDismiss: { send(.modalDismissed) },
                            onReset: { send(.resetTapped) }
                        )
                    }
                }

                if let helpTarget = state.helpTarget, case .yaku(let yakuId) = helpTarget {
                    ModalOverlay {
                        YakuHelpModal(yakuId: yakuId, tileDesign: state.tileDesign) {
                            send(.modalDismissed)
                        }
                    }
                }

                if let helpTarget = state.helpTarget, case .yakuhai = helpTarget {
                    ModalOverlay {
                        YakuhaiHelpModal {
                            send(.modalDismissed)
                        }
                    }
                }

                if state.isSettingsPresented {
                    ModalOverlay {
                        SettingsModal(
                            kuiTan: Binding(
                                get: { state.kuiTan },
                                set: { send(.kuiTanChanged($0)) }
                            ),
                            kiriage: Binding(
                                get: { state.kiriage },
                                set: { send(.kiriageChanged($0)) }
                            ),
                            kazoe: Binding(
                                get: { state.kazoe },
                                set: { send(.kazoeChanged($0)) }
                            ),
                            tileDesign: Binding(
                                get: { state.tileDesign },
                                set: { send(.tileDesignChanged($0)) }
                            ),
                            onDismiss: { send(.modalDismissed) }
                        )
                    }
                }
            }
            .animation(
                .spring(response: 0.3, dampingFraction: 0.8),
                value: [state.isResultPresented, state.isSettingsPresented, state.helpTarget != nil]
            )
        }
    }

    // MARK: - Background

    private var backgroundView: some View {
        ZStack {
            // ベース背景色
            Color.appBackground
                .ignoresSafeArea()

            // ぼかし円 - コーラル
            Circle()
                .fill(Color.appPrimary.opacity(0.3))
                .frame(width: 400, height: 400)
                .blur(radius: 104)
                .offset(x: -104, y: -200)

            // ぼかし円 - ミント
            Circle()
                .fill(Color.appAccent.opacity(0.25))
                .frame(width: 352, height: 352)
                .blur(radius: 88)
                .offset(x: 152, y: 104)

            // ぼかし円 - イエロー
            Circle()
                .fill(Color.appAccentYellow.opacity(0.2))
                .frame(width: 304, height: 304)
                .blur(radius: 80)
                .offset(x: -48, y: 400)
        }
    }

    // MARK: - Custom Toolbar

    private var customToolbar: some View {
        HStack {
            // ロゴマーク + タイトル
            HStack(spacing: Space.medium) {
                TsumoRonMark(size: 32)

                Text("ツモロン")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)
            }

            Spacer()

            // 設定ボタン
            Button {
                send(.settingsTapped)
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Color.appTextPrimary)
                    .frame(width: 48, height: 48)
                    .glassEffect(.regular.interactive(), in: .circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("設定")
        }
        .padding(.horizontal, Space.medium)
        .padding(.vertical, Space.small)
        .background(.ultraThinMaterial)
    }

    // MARK: - Yaku Section

    @ViewBuilder
    private func yakuSection(han: Int, yaku: [YakuDefinition]) -> some View {
        SectionCard(title: han >= 13 ? "役満" : "\(han)翻") {
            ForEach(yaku, id: \.id) { def in
                yakuButtonRow(def)
            }
        }
    }

    @ViewBuilder
    private func yakuButtonRow(_ def: YakuDefinition) -> some View {
        let isImplied = state.impliedYaku.contains(def.id)
        let isOn = state.selectedYaku.contains(def.id) || isImplied
        let isEnabled = isOn || state.isSelectable(def.id)

        HStack(spacing: Space.small) {
            // 役名ボタン
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    send(.yakuTapped(def.id))
                }
            } label: {
                HStack {
                    if let ruby = def.ruby {
                        RubyText(
                            def.name,
                            ruby: ruby,
                            fontSize: 16,
                            fontWeight: .semibold,
                            color: isOn ? .white : Color.appTextPrimary
                        )
                    } else {
                        Text(def.name)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(
                                isOn ? .white : Color.appTextPrimary
                            )
                    }

                    Spacer()

                    // 選んだ役と一緒に必ず付く役
                    if isImplied {
                        Text("自動")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))
                    }

                    // 鳴き時の翻数
                    if state.isNaki, let nakiHan = def.nakiHan {
                        Text("\(nakiHan)翻")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(
                                isOn
                                    ? .white.opacity(0.9)
                                    : Color.appTextSecondary
                            )
                    }
                }
                .padding(.horizontal, Space.large)
                .padding(.vertical, Space.small)
                .frame(minHeight: 56)
                .background(
                    Capsule()
                        .fill(
                            isOn
                                ? Color.appPrimary
                                : Color.appCardBackground
                        )
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            isOn
                                ? Color.clear
                                : Color.appPrimary.opacity(0.3),
                            lineWidth: 1.5
                        )
                )
            }
            .allowsHitTesting(!isImplied)
            .disabled(!isEnabled)
            .opacity(isEnabled ? 1.0 : 0.4)
            .sensoryFeedback(.selection, trigger: isOn)
            .accessibilityAddTraits(isOn ? .isSelected : [])

            // ? ボタン
            HelpButton(label: def.name) {
                send(.helpTapped(.yaku(def.id)))
            }
        }
    }

    // MARK: - Other Section

    @ViewBuilder
    private var otherSection: some View {
        SectionCard(title: "その他") {
            // 役牌
            HStack {
                Text("役牌")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                HelpButton(label: "役牌") {
                    send(.helpTapped(.yakuhai))
                }

                CountStepper(
                    label: "役牌",
                    count: state.effectiveYakuhaiCount,
                    minCount: state.minYakuhaiCount,
                    maxCount: state.maxYakuhaiCount
                ) {
                    send(.yakuhaiCountChanged($0))
                }
            }
            .settingRow()

            // ドラ
            HStack {
                Text("ドラ")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                CountStepper(label: "ドラ", count: state.doraCount) {
                    send(.doraCountChanged($0))
                }
            }
            .settingRow()

            // 符
            HStack {
                Text("符")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                if let fixedFu = state.fixedFu {
                    // 七対子・平和は符が決まっているため選択不可
                    Text("\(fixedFu)符（自動）")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.appTextSecondary)
                } else {
                    Picker("符", selection: Binding(
                        get: { state.effectiveFu },
                        set: { send(.fuChanged($0)) }
                    )) {
                        ForEach(state.availableFu, id: \.self) { fu in
                            Text("\(fu)符").tag(fu)
                        }
                    }
                    .pickerStyle(.menu)
                    .labelsHidden()
                    .tint(Color.appPrimary)
                }
            }
            .settingRow()

            // 鳴きあり
            Toggle(isOn: Binding(
                get: { state.isNaki },
                set: { _ in send(.nakiToggled) }
            )) {
                Text("鳴きあり")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)
            }
            .tint(Color.appPrimary)
            .settingRow()

            // 親/子
            VStack(alignment: .leading, spacing: Space.small) {
                Text("親/子")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)

                Picker("親/子", selection: Binding(
                    get: { state.playerType },
                    set: { send(.playerTypeChanged($0)) }
                )) {
                    Text("親").tag(PlayerType.dealer)
                    Text("子").tag(PlayerType.nonDealer)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .settingRow()

            // ツモ/ロン
            VStack(alignment: .leading, spacing: Space.small) {
                Text("ツモ/ロン")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)

                Picker("ツモ/ロン", selection: Binding(
                    get: { state.winType },
                    set: { send(.winTypeChanged($0)) }
                )) {
                    Text("ツモ").tag(WinType.tsumo)
                    Text("ロン").tag(WinType.ron)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .settingRow()
        }
    }

    // MARK: - Calculate Button

    private var calculateButton: some View {
        Button {
            send(.calculateTapped)
        } label: {
            HStack(spacing: Space.medium) {
                Text(state.hasYaku ? "計算する" : "役を選んでください")
                    .font(.system(size: 20, weight: .bold, design: .rounded))

                if state.hasYaku {
                    Spacer()

                    Text("\(state.totalHan)翻")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding(.horizontal, Space.medium)
                        .padding(.vertical, Space.small)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.3))
                        )
                }
            }
            .foregroundStyle(state.hasYaku ? .white : Color.appTextPrimary)
            .padding(.horizontal, Space.large)
            .padding(.vertical, Space.small)
            .frame(maxWidth: .infinity, minHeight: 64)
            .background {
                // 後ろの役ボタンが透けて文字と重ならないよう、不透明にする
                Capsule().fill(Color.white)
                Capsule().fill(state.hasYaku ? Color.appAccent : Color.appTextSecondary.opacity(0.3))
            }
            .shadow(color: .black.opacity(0.16), radius: 8, x: 0, y: 8)
        }
        .buttonStyle(CalculateButtonStyle())
        .disabled(!state.hasYaku)
        .sensoryFeedback(.impact, trigger: state.isResultPresented)
    }

    // MARK: - Helper

    private func send(_ intent: AppIntent) {
        reducer.reduce(state: state, intent: intent)
    }
}

/// 計算ボタンのスタイル。無効のときも案内の文字が読めるよう、薄くしない
private struct CalculateButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
}
