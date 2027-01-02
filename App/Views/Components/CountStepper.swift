import SwiftUI

/// ＋−ボタンで個数を変える部品
struct CountStepper: View {
    let label: String  // 読み上げ用の項目名
    let count: Int
    var minCount = 0
    var maxCount: Int?
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button {
                onChange(count - 1)
            } label: {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.appTextSecondary)
                    .frame(width: 48, height: 48)
                    .contentShape(.rect)
            }
            .disabled(count <= minCount)
            .opacity(count <= minCount ? 0.4 : 1)
            .accessibilityLabel("\(label)を減らす")

            Text("\(count)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)
                .frame(minWidth: 32)

            Button {
                onChange(count + 1)
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.appPrimary)
                    .frame(width: 48, height: 48)
                    .contentShape(.rect)
            }
            .disabled(count == maxCount)
            .opacity(count == maxCount ? 0.4 : 1)
            .accessibilityLabel("\(label)を増やす")
        }
        // 押せる範囲だけを広げ、行の高さと右端の位置は変えない
        .padding(.vertical, -Space.small)
        .padding(.trailing, -Space.small)
    }
}

#Preview {
    CountStepper(label: "ドラ", count: 2) { _ in }
}
