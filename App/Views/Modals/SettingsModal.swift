import SwiftUI
import TsumoRonCore

struct SettingsModal: View {
    @Binding var kuiTan: Bool
    @Binding var kiriage: Bool
    @Binding var kazoe: Bool
    @Binding var tileDesign: TileDesign
    let onDismiss: () -> Void

    var body: some View {
        ModalCard(title: "設定", maxWidth: 504, maxHeight: 512, onDismiss: onDismiss) {
            ScrollView {
                // 設定項目
                VStack(spacing: 0) {
                    settingToggle("喰いタンあり", description: "鳴いてもタンヤオが成立します", isOn: $kuiTan)

                    Divider()
                        .padding(.leading, Space.medium)

                    settingToggle("切り上げ満貫", description: "30符4翻、60符3翻を満貫とします", isOn: $kiriage)

                    Divider()
                        .padding(.leading, Space.medium)

                    settingToggle("数え役満", description: "13翻以上を役満とします", isOn: $kazoe)

                    Divider()
                        .padding(.leading, Space.medium)

                    tileDesignPicker
                }
            }
        }
    }

    private var tileDesignPicker: some View {
        VStack(alignment: .leading, spacing: Space.medium) {
            Text("牌のデザイン")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)

            HStack(spacing: Space.small) {
                ForEach(TileDesign.allCases) { design in
                    tileDesignButton(design)
                }
            }
        }
        .padding(Space.medium)
    }

    private func tileDesignButton(_ design: TileDesign) -> some View {
        let isSelected = tileDesign == design
        return Button {
            tileDesign = design
        } label: {
            VStack(spacing: Space.small) {
                HStack(spacing: 2) {
                    TileView(.manzu(5), design: design)
                    TileView(.pinzu(5), design: design)
                }

                Text(design.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)
            }
            .padding(.vertical, Space.medium)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: Radius.medium)
                    .fill(isSelected ? Color.appPrimary.opacity(0.12) : Color.appCardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Radius.medium)
                    .strokeBorder(isSelected ? Color.appPrimary : Color.appTextSecondary.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(design.name)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private func settingToggle(_ title: String, description: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: Space.small) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Text(description)
                    .font(.system(size: 13, weight: .regular, design: .rounded))
                    .foregroundStyle(Color.appTextSecondary)
            }
        }
        .tint(Color.appPrimary)
        .padding(Space.medium)
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3)
            .ignoresSafeArea()

        SettingsModal(
            kuiTan: .constant(true),
            kiriage: .constant(false),
            kazoe: .constant(true),
            tileDesign: .constant(.realistic),
            onDismiss: {}
        )
    }
}
