import SwiftUI
import TsumoRonCore

struct ResultModal: View {
    let score: Score
    let onDismiss: () -> Void
    let onReset: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            HStack {
                Text("計算結果")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                ModalCloseButton(action: onDismiss)
            }
            .padding(16)

            Divider()

            ScrollView {
                VStack(spacing: 24) {
                    // 点数表示
                    VStack(spacing: 16) {
                        // 和了者がもらう合計点
                        totalPointsView

                        // 誰がいくら払うか
                        paymentView

                        // 翻数・符のバッジ
                        HStack(spacing: 16) {
                            HStack(spacing: 8) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 14))
                                Text("\(score.hand.totalHan)翻")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.appPrimary)
                            )

                            HStack(spacing: 8) {
                                Image(systemName: "square.grid.3x3.fill")
                                    .font(.system(size: 14))
                                Text("\(score.hand.fu)符")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.appAccent)
                            )
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.appBackground.opacity(0.5))
                    )
                    .padding(.horizontal, 16)

                    // 役の一覧（内訳）
                    if !score.hand.yaku.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("内訳")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.appTextPrimary)

                            VStack(spacing: 0) {
                                ForEach(Array(score.hand.yaku.enumerated()), id: \.element.id) { index, yaku in
                                    HStack {
                                        HStack(spacing: 8) {
                                            Circle()
                                                .fill(Color.appPrimary.opacity(0.2))
                                                .frame(width: 8, height: 8)

                                            Text(yaku.name)
                                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                                .foregroundStyle(Color.appTextPrimary)
                                        }

                                        Spacer()

                                        Text("\(yaku.han)翻")
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundStyle(Color.appPrimary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 16)

                                    if index < score.hand.yaku.count - 1 {
                                        Divider()
                                            .padding(.leading, 16)
                                    }
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.5))
                            )
                        }
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 16)
            }

            Divider()

            // フッター（スクロールしても常に表示）
            HStack(spacing: 16) {
                Button {
                    onReset()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                        Text("リセット")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(Color.appTextPrimary)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        Capsule()
                            .fill(Color.appTextSecondary.opacity(0.15))
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(Color.appTextSecondary, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)

                Button {
                    onDismiss()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("完了")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .glassEffect(.regular.tint(Color.appAccent).interactive(), in: .capsule)
                }
                .buttonStyle(.plain)
            }
            .padding(16)
        }
        .frame(maxWidth: 600, maxHeight: 704)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(16)
    }

    private var totalPointsView: some View {
        VStack(spacing: 0) {
            if isTsumo {
                Text("合計")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)
            }

            Text("\(score.payment.totalPoints)点")
                .font(.system(size: 56, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.appPrimary, Color.appAccent],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        }
    }

    private var isTsumo: Bool {
        switch score.payment {
        case .dealerTsumo, .nonDealerTsumo: true
        case .dealerRon, .nonDealerRon: false
        }
    }

    @ViewBuilder
    private var paymentView: some View {
        switch score.payment {
        case .dealerTsumo(let fromEach):
            paymentCell(payer: "子1人につき", amount: "\(fromEach)点")

        case .nonDealerTsumo(let fromDealer, let fromNonDealer):
            HStack(spacing: 8) {
                paymentCell(payer: "子1人につき", amount: "\(fromNonDealer)点")
                paymentCell(payer: "親", amount: "\(fromDealer)点")
            }

        case .dealerRon, .nonDealerRon:
            Text("放銃した人が全額支払い")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Color.appTextSecondary)
        }
    }

    private func paymentCell(payer: LocalizedStringKey, amount: LocalizedStringKey) -> some View {
        VStack(spacing: 8) {
            Text(payer)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Color.appTextSecondary)

            Text(amount)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.horizontal, 8)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
        )
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()

        ResultModal(
            score: Score(
                hand: Hand(
                    yaku: [
                        Yaku(id: "riichi", name: "リーチ", han: 1),
                        Yaku(id: "tsumo", name: "門前ツモ", han: 1),
                        Yaku(id: "pinfu", name: "平和", han: 1)
                    ],
                    fu: 20,
                    playerType: .nonDealer,
                    winType: .tsumo
                ),
                payment: .nonDealerTsumo(fromDealer: 1300, fromNonDealer: 700)
            ),
            onDismiss: {},
            onReset: {}
        )
    }
}
