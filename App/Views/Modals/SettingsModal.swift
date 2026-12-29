import SwiftUI

struct SettingsModal: View {
    @Binding var kuiTan: Bool
    @Binding var kiriage: Bool
    @Binding var kazoe: Bool
    let onDismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            HStack {
                Text("設定")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                ModalCloseButton(action: onDismiss)
            }
            .padding(16)

            Divider()

            // 設定項目
            VStack(spacing: 0) {
                Toggle(isOn: $kuiTan) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("喰いタンあり")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)

                        Text("鳴いてもタンヤオが成立します")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.appTextSecondary)
                    }
                }
                .tint(Color.appPrimary)
                .padding(16)

                Divider()
                    .padding(.leading, 16)

                Toggle(isOn: $kiriage) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("切り上げ満貫")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)

                        Text("30符4翻、60符3翻を満貫とします")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.appTextSecondary)
                    }
                }
                .tint(Color.appPrimary)
                .padding(16)

                Divider()
                    .padding(.leading, 16)

                Toggle(isOn: $kazoe) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("数え役満")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.appTextPrimary)

                        Text("13翻以上を役満とします")
                            .font(.system(size: 13, weight: .regular, design: .rounded))
                            .foregroundStyle(Color.appTextSecondary)
                    }
                }
                .tint(Color.appPrimary)
                .padding(16)
            }

            Spacer()
        }
        .frame(maxWidth: 504, maxHeight: 400)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(16)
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
