import SwiftUI
import TsumoRonCore

struct YakuHelpModal: View {
    let yakuId: String
    var tileDesign: TileDesign = .realistic
    let onDismiss: () -> Void

    private var definition: YakuDefinition? {
        YakuDefinition.definitions[yakuId]
    }

    var body: some View {
        ModalCard(title: definition?.name ?? "役の説明", onDismiss: onDismiss) {
            if let def = definition {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.large) {
                        // 翻数バッジ
                        HStack(spacing: Space.small) {
                            CapsuleBadge(text: "門前 \(def.menzenHan)翻", systemImage: "star.fill", color: .appPrimary)

                            if let nakiHan = def.nakiHan {
                                CapsuleBadge(text: "鳴き \(nakiHan)翻", systemImage: "person.2.fill", color: .appAccent)
                            } else {
                                CapsuleBadge(text: "鳴き 不可", systemImage: "xmark.circle.fill", color: .appTextSecondary)
                            }
                        }
                        .padding(.horizontal, Space.medium)

                        // 説明文
                        Text(def.description)
                            .font(.system(size: 16, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)
                            .lineSpacing(Space.small)
                            .padding(.horizontal, Space.medium)

                        // 牌姿例
                        if let example = def.example {
                            VStack(alignment: .leading, spacing: Space.small) {
                                Text("牌姿の例")
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.appTextPrimary)

                                HandView(example: example, design: tileDesign)
                                    .padding(Space.medium)
                                    .frame(maxWidth: .infinity)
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
            } else {
                Text("役の情報が見つかりません")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)
                    .padding(Space.medium)
            }
        }
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()

        YakuHelpModal(yakuId: "pinfu") {}
    }
}

#Preview("清一色") {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()

        YakuHelpModal(yakuId: "chinitsu") {}
    }
}
