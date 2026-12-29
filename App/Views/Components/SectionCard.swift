import SwiftUI

/// 見出し付きの白いセクションカード
struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Space.medium) {
            Text(title)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(Color.appTextPrimary)

            VStack(spacing: Space.small) {
                content
            }
        }
        .padding(Space.medium)
        .background(
            RoundedRectangle(cornerRadius: Radius.large)
                .fill(Color.white.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
}

extension View {
    /// セクションカード内の1項目の枠
    func settingRow() -> some View {
        padding(Space.medium)
            .background(
                RoundedRectangle(cornerRadius: Radius.medium)
                    .fill(Color.appCardBackground)
            )
    }
}

#Preview {
    SectionCard(title: "その他") {
        Text("項目")
            .frame(maxWidth: .infinity)
            .settingRow()
    }
    .padding()
    .background(Color.appBackground)
}
