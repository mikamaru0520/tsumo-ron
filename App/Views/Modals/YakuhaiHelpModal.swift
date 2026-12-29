import SwiftUI

struct YakuhaiHelpModal: View {
    let onDismiss: () -> Void

    var body: some View {
        ModalCard(title: "役牌", onDismiss: onDismiss) {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.large) {
                    // 翻数バッジ
                    HStack(spacing: Space.small) {
                        CapsuleBadge(text: "1翻/種", systemImage: "star.fill", color: .appPrimary)

                        CapsuleBadge(text: "鳴き 可", systemImage: "person.2.fill", color: .appAccent)
                    }
                    .padding(.horizontal, Space.medium)

                    // 説明文
                    VStack(alignment: .leading, spacing: Space.small) {
                        Text("役牌とは、三元牌（白・發・中）や場風牌・自風牌を刻子（同じ牌3枚）で揃えた時に成立する役です。")
                            .font(.system(size: 16, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)
                            .lineSpacing(Space.small)

                        Text("各役牌ごとに1翻が加算されます。複数の役牌を揃えれば、その分だけ翻数が増えます。")
                            .font(.system(size: 16, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)
                            .lineSpacing(Space.small)
                    }
                    .padding(.horizontal, Space.medium)

                    // 役牌の種類
                    VStack(alignment: .leading, spacing: Space.medium) {
                        Text("役牌の種類")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)

                        VStack(spacing: 0) {
                            yakuhaiRow(title: "三元牌", items: ["白（ハク）", "發（ハツ）", "中（チュン）"])

                            Divider()
                                .padding(.leading, Space.medium)

                            yakuhaiRow(title: "場風牌", items: ["現在の場の風（東場なら東、南場なら南）"])

                            Divider()
                                .padding(.leading, Space.medium)

                            yakuhaiRow(title: "自風牌", items: ["自分の座っている風（東家なら東、南家なら南など）"])
                        }
                        .background(
                            RoundedRectangle(cornerRadius: Radius.medium)
                                .fill(Color.white.opacity(0.5))
                        )
                    }
                    .padding(.horizontal, Space.medium)

                    // 補足説明
                    VStack(alignment: .leading, spacing: Space.small) {
                        Text("💡 ポイント")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)

                        VStack(alignment: .leading, spacing: Space.small) {
                            pointRow("役牌は鳴いても成立します")

                            pointRow("自風牌と場風牌が同じ場合（東場の東家など）は2翻になります")

                            pointRow("役牌を複数揃えることで、小三元や大三元といった上位役も狙えます")
                        }
                        .padding(Space.medium)
                        .background(
                            RoundedRectangle(cornerRadius: Radius.medium)
                                .fill(Color.appAccentYellow.opacity(0.15))
                        )
                    }
                    .padding(.horizontal, Space.medium)
                }
                .padding(.vertical, Space.medium)
            }
        }
    }

    private func pointRow(_ text: String) -> some View {
        HStack(alignment: .top, spacing: Space.small) {
            Text("•")
                .foregroundStyle(Color.appPrimary)
            Text(text)
                .font(.system(size: 15, design: .rounded))
                .foregroundStyle(Color.appTextSecondary)
        }
    }

    @ViewBuilder
    private func yakuhaiRow(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: Space.small) {
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)

            ForEach(items, id: \.self) { item in
                Text("・\(item)")
                    .font(.system(size: 15, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Space.medium)
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()

        YakuhaiHelpModal {}
    }
}
