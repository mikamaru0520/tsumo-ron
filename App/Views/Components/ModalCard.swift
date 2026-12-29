import SwiftUI

/// モーダルの共通の枠（見出し・閉じるボタン・中身・固定フッター）
struct ModalCard<Content: View, Footer: View>: View {
    let title: String
    var maxWidth: CGFloat = 600
    var maxHeight: CGFloat?
    let onDismiss: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.appTextPrimary)

                Spacer()

                ModalCloseButton(action: onDismiss)
            }
            .padding(Space.medium)

            Divider()

            content

            if Footer.self != EmptyView.self {
                Divider()

                footer
                    .padding(Space.medium)
            }
        }
        .frame(maxWidth: maxWidth, maxHeight: maxHeight)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: Radius.large))
        .padding(Space.medium)
    }
}

extension ModalCard where Footer == EmptyView {
    init(
        title: String,
        maxWidth: CGFloat = 600,
        maxHeight: CGFloat? = nil,
        onDismiss: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title: title,
            maxWidth: maxWidth,
            maxHeight: maxHeight,
            onDismiss: onDismiss,
            content: content,
            footer: { EmptyView() }
        )
    }
}

/// モーダル右上の閉じる（×）ボタン
struct ModalCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color.appTextPrimary)
                .frame(width: 48, height: 48)
                .background(
                    Circle()
                        .fill(Color.appTextSecondary.opacity(0.15))
                )
        }
        .accessibilityLabel("閉じる")
    }
}

#Preview {
    ZStack {
        Color.appBackground
            .ignoresSafeArea()

        ModalCard(title: "見出し", maxHeight: 400, onDismiss: {}) {
            Spacer()
        } footer: {
            Text("フッター")
        }
    }
}
