import SwiftUI

/// 半透明背景付きのモーダルオーバーレイ
struct ModalOverlay<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            // 半透明の背景
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            // モーダルコンテンツ
            content
                .transition(.scale(scale: 0.9).combined(with: .opacity))
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: true)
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

#Preview("閉じるボタン") {
    ModalCloseButton {}
}
