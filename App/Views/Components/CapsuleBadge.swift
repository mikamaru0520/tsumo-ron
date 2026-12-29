import SwiftUI

/// 翻数・符などを示すカプセル型のバッジ
struct CapsuleBadge: View {
    let text: String
    let systemImage: String
    let color: Color
    var fontSize: CGFloat = 14

    var body: some View {
        HStack(spacing: Space.small) {
            Image(systemName: systemImage)
                .font(.system(size: 14))
            Text(text)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, Space.medium)
        .padding(.vertical, Space.small)
        .background(
            Capsule()
                .fill(color)
        )
    }
}

#Preview {
    HStack {
        CapsuleBadge(text: "3翻", systemImage: "star.fill", color: .appPrimary)
        CapsuleBadge(text: "30符", systemImage: "square.grid.3x3.fill", color: .appAccent)
    }
}
