import SwiftUI

/// 半透明背景付きのモーダルオーバーレイ
///
/// 出し入れのアニメーションは、表示を切り替える側の `.animation` に合わせる
struct ModalOverlay<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isShown = false

    var body: some View {
        ZStack {
            // 半透明の背景
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            // モーダルコンテンツ
            content
                .scaleEffect(isShown || reduceMotion ? 1 : 0.9)
                .accessibilityAddTraits(.isModal)  // 後ろの画面を読み上げない
        }
        .transition(.opacity)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isShown = true
            }
        }
    }
}

#Preview {
    ModalOverlay {
        Text("モーダル")
            .padding(Space.large)
            .background(Color.appCardBackground)
    }
}
