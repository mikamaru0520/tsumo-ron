import SwiftUI

struct SettingsModal: View {
    @Binding var kuiTan: Bool
    @Binding var kiriage: Bool
    @Binding var kazoe: Bool
    let onDismiss: () -> Void

    var body: some View {
        ModalCard(title: "設定", maxWidth: 504, maxHeight: 400, onDismiss: onDismiss) {
            // 設定項目
            VStack(spacing: 0) {
                settingToggle("喰いタンあり", description: "鳴いてもタンヤオが成立します", isOn: $kuiTan)

                Divider()
                    .padding(.leading, Space.medium)

                settingToggle("切り上げ満貫", description: "30符4翻、60符3翻を満貫とします", isOn: $kiriage)

                Divider()
                    .padding(.leading, Space.medium)

                settingToggle("数え役満", description: "13翻以上を役満とします", isOn: $kazoe)
            }

            Spacer()
        }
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
            onDismiss: {}
        )
    }
}
