import SwiftUI
import TsumoRonCore

struct ResultModal: View {
    let score: Score
    var hasIgnoredYaku = false  // 役満のため数えなかった役やドラがあるか
    let onDismiss: () -> Void
    let onReset: () -> Void

    @State private var hasMoreBelow = false  // 下に続きがあるか

    var body: some View {
        ModalCard(title: "計算結果", maxHeight: 704, onDismiss: onDismiss) {
            ScrollView {
                VStack(spacing: Space.large) {
                    // 点数表示
                    VStack(spacing: Space.medium) {
                        // 和了者がもらう合計点
                        totalPointsView

                        // 誰がいくら払うか
                        paymentView

                        // 翻数・符のバッジ
                        HStack(spacing: Space.medium) {
                            CapsuleBadge(text: "\(score.hand.totalHan)翻", systemImage: "star.fill", color: .appPrimary, fontSize: 16)

                            // 役満の点数に符は関係しない
                            if !score.hand.isYakuman {
                                CapsuleBadge(text: "\(score.hand.fu)符", systemImage: "square.grid.3x3.fill", color: .appAccent, fontSize: 16)
                            }
                        }
                    }
                    .padding(Space.large)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: Radius.large)
                            .fill(Color.appBackground.opacity(0.5))
                    )
                    .padding(.horizontal, Space.medium)

                    // 役の一覧（内訳）
                    if !score.hand.yaku.isEmpty {
                        VStack(alignment: .leading, spacing: Space.medium) {
                            Text("内訳（\(score.hand.yaku.count)件）")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.appTextPrimary)

                            if hasIgnoredYaku {
                                Text("役満のため、ほかの役とドラは数えません")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundStyle(Color.appTextSecondary)
                            }

                            VStack(spacing: 0) {
                                ForEach(Array(score.hand.yaku.enumerated()), id: \.element.id) { index, yaku in
                                    HStack {
                                        HStack(spacing: Space.small) {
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
                                    .padding(.horizontal, Space.medium)
                                    .padding(.vertical, Space.small)

                                    if index < score.hand.yaku.count - 1 {
                                        Divider()
                                            .padding(.leading, Space.medium)
                                    }
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: Radius.medium)
                                    .fill(Color.white.opacity(0.5))
                            )
                        }
                        .padding(.horizontal, Space.medium)
                    }
                }
                .padding(.vertical, Space.medium)
            }
            .onScrollGeometryChange(for: Bool.self) { geometry in
                geometry.contentSize.height - geometry.visibleRect.maxY > 8
            } action: { _, hasMore in
                withAnimation(.easeOut(duration: 0.2)) {
                    hasMoreBelow = hasMore
                }
            }
            .overlay(alignment: .bottom) {
                scrollHint
                    .opacity(hasMoreBelow ? 1 : 0)
            }
        } footer: {
            // スクロールしても常に表示
            HStack(spacing: Space.medium) {
                Button {
                    onReset()
                } label: {
                    HStack(spacing: Space.small) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 16, weight: .semibold))
                        Text("リセット")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(Color.appTextPrimary)
                    .padding(.vertical, Space.small)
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
                    HStack(spacing: Space.small) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 16, weight: .semibold))
                        Text("完了")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .padding(.vertical, Space.small)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .glassEffect(.regular.tint(Color.appAccent).interactive(), in: .capsule)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// 下に続きがあることを示す、ぼかしと矢印
    private var scrollHint: some View {
        LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom)
            .frame(height: 48)
            .overlay(alignment: .bottom) {
                Image(systemName: "chevron.compact.down")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.appTextSecondary)
                    .padding(.bottom, Space.small)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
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
            HStack(spacing: Space.small) {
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
        VStack(spacing: Space.small) {
            Text(payer)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Color.appTextSecondary)

            Text(amount)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .padding(.horizontal, Space.small)
        .padding(.vertical, Space.medium)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: Radius.medium)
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
