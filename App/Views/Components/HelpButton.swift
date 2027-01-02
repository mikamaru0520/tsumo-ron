import SwiftUI

/// 役の説明を開く「?」ボタン
struct HelpButton: View {
    let label: String  // 読み上げ用の役名
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "questionmark.circle.fill")
                .font(.system(size: 24))
                .foregroundStyle(Color.appAccentYellow)
                .frame(width: 48, height: 48)
                .contentShape(.rect)
        }
        // 押せる範囲だけを広げ、見た目の余白は増やさない
        .padding(.horizontal, -Space.small)
        .padding(.vertical, -Space.small)
        .accessibilityLabel("\(label)の説明")
    }
}

#Preview {
    HelpButton(label: "平和") {}
}
