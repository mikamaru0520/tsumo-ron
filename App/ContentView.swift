import SwiftUI
import TsumoRonCore

struct ContentView: View {
    @State private var state = AppState()
    private let reducer = AppReducer()

    // 役を翻数ごとにグループ分け
    private let yakuByHan: [(han: Int, yaku: [YakuDefinition])] = [
        (1, YakuDefinition.definitions.values.filter { $0.menzenHan == 1 && !["ton", "nan", "sha", "pei", "haku", "hatsu", "chun"].contains($0.id) }.sorted(by: { $0.id < $1.id })),
        (2, YakuDefinition.definitions.values.filter { $0.menzenHan == 2 }.sorted(by: { $0.id < $1.id })),
        (3, YakuDefinition.definitions.values.filter { $0.menzenHan == 3 }.sorted(by: { $0.id < $1.id })),
        (6, YakuDefinition.definitions.values.filter { $0.menzenHan == 6 }.sorted(by: { $0.id < $1.id })),
        (13, YakuDefinition.definitions.values.filter { $0.menzenHan == 13 || $0.menzenHan == 26 }.sorted(by: { $0.id < $1.id }))
    ]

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
                    VStack(spacing: 24) {
                        // 役のセクション
                        ForEach(yakuByHan, id: \.han) { group in
                            yakuSection(han: group.han, yaku: group.yaku)
                        }

                        // その他セクション
                        otherSection
                    }
                    .padding()
                    .padding(.bottom, 104)
                }
            }

            // 計算ボタン（浮遊）
            VStack {
                Spacer()
                calculateButton
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                    // 結果モーダルの下からはみ出して見えるため隠す
                    .opacity(state.isResultPresented ? 0 : 1)
            }
        }
        .overlay {
            // モーダル
            if state.isResultPresented, let score = state.calculatedScore {
                ModalOverlay {
                    ResultModal(
                        score: score,
                        onDismiss: { send(.modalDismissed) },
                        onReset: { send(.resetTapped) }
                    )
                }
            }

            if let helpTarget = state.helpTarget, case .yaku(let yakuId) = helpTarget {
                ModalOverlay {
                    YakuHelpModal(yakuId: yakuId) {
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
                        onDismiss: { send(.modalDismissed) }
                    )
                }
            }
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
            HStack(spacing: 16) {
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
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial)
    }

    // MARK: - Yaku Section

    @ViewBuilder
    private func yakuSection(han: Int, yaku: [YakuDefinition]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // セクションヘッダー
            Text(han >= 13 ? "役満" : "\(han)翻")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)

            // 役ボタン
            VStack(spacing: 8) {
                ForEach(yaku, id: \.id) { def in
                    yakuButtonRow(def)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }

    @ViewBuilder
    private func yakuButtonRow(_ def: YakuDefinition) -> some View {
        HStack(spacing: 8) {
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
                            color: state.selectedYaku.contains(def.id) ? .white : Color.appTextPrimary
                        )
                    } else {
                        Text(def.name)
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(
                                state.selectedYaku.contains(def.id) ? .white : Color.appTextPrimary
                            )
                    }

                    Spacer()

                    // 鳴き時の翻数
                    if state.isNaki, let nakiHan = def.nakiHan {
                        Text("\(nakiHan)翻")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(
                                state.selectedYaku.contains(def.id)
                                    ? .white.opacity(0.9)
                                    : Color.appTextSecondary
                            )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .frame(minHeight: 56)
                .background(
                    Capsule()
                        .fill(
                            state.selectedYaku.contains(def.id)
                                ? Color.appPrimary
                                : Color.appCardBackground
                        )
                )
                .overlay(
                    Capsule()
                        .strokeBorder(
                            state.selectedYaku.contains(def.id)
                                ? Color.clear
                                : Color.appPrimary.opacity(0.3),
                            lineWidth: 1.5
                        )
                )
            }
            .disabled(!state.isSelectable(def.id))
            .opacity(state.isSelectable(def.id) ? 1.0 : 0.4)
            .sensoryFeedback(.selection, trigger: state.selectedYaku.contains(def.id))

            // ? ボタン
            Button {
                send(.helpTapped(.yaku(def.id)))
            } label: {
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.appAccentYellow)
            }
            .sensoryFeedback(.selection, trigger: state.helpTarget != nil)
        }
    }

    // MARK: - Other Section

    @ViewBuilder
    private var otherSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("その他")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)

            VStack(spacing: 8) {
                // 役牌
                HStack {
                    Text("役牌")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appTextPrimary)

                    Spacer()

                    // ? ボタン
                    Button {
                        send(.helpTapped(.yakuhai))
                    } label: {
                        Image(systemName: "questionmark.circle.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(Color.appAccentYellow)
                    }

                    // ステッパー
                    HStack(spacing: 16) {
                        Button {
                            send(.yakuhaiCountChanged(max(0, state.yakuhaiCount - 1)))
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        .disabled(state.yakuhaiCount == 0)

                        Text("\(state.yakuhaiCount)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)
                            .frame(minWidth: 32)

                        Button {
                            send(.yakuhaiCountChanged(min(4, state.yakuhaiCount + 1)))
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(Color.appPrimary)
                        }
                        .disabled(state.yakuhaiCount == 4)
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )

                // ドラ
                HStack {
                    Text("ドラ")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appTextPrimary)

                    Spacer()

                    HStack(spacing: 16) {
                        Button {
                            send(.doraCountChanged(max(0, state.doraCount - 1)))
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        .disabled(state.doraCount == 0)

                        Text("\(state.doraCount)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)
                            .frame(minWidth: 32)

                        Button {
                            send(.doraCountChanged(state.doraCount + 1))
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(Color.appPrimary)
                        }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )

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
                        Picker("", selection: Binding(
                            get: { state.fu },
                            set: { send(.fuChanged($0)) }
                        )) {
                            ForEach(AppState.selectableFu, id: \.self) { fu in
                                Text("\(fu)符").tag(fu)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Color.appPrimary)
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )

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
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )

                // 親/子
                VStack(alignment: .leading, spacing: 8) {
                    Text("親/子")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appTextSecondary)

                    Picker("", selection: Binding(
                        get: { state.playerType },
                        set: { send(.playerTypeChanged($0)) }
                    )) {
                        Text("親").tag(PlayerType.dealer)
                        Text("子").tag(PlayerType.nonDealer)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )

                // ツモ/ロン
                VStack(alignment: .leading, spacing: 8) {
                    Text("ツモ/ロン")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.appTextSecondary)

                    Picker("", selection: Binding(
                        get: { state.winType },
                        set: { send(.winTypeChanged($0)) }
                    )) {
                        Text("ツモ").tag(WinType.tsumo)
                        Text("ロン").tag(WinType.ron)
                    }
                    .pickerStyle(.segmented)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.appCardBackground)
                )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }

    // MARK: - Calculate Button

    private var calculateButton: some View {
        Button {
            send(.calculateTapped)
        } label: {
            HStack(spacing: 16) {
                Text(state.hasYaku ? "計算する" : "役を選んでください")
                    .font(.system(size: 20, weight: .bold, design: .rounded))

                if state.hasYaku {
                    Spacer()

                    Text("\(state.totalHan)翻")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.3))
                        )
                }
            }
            .foregroundStyle(state.hasYaku ? .white : Color.appTextPrimary)
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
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
