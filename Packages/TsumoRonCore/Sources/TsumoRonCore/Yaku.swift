/// 役の定義
public struct Yaku: Sendable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let han: Int  // 翻数
    public let isYakuman: Bool  // 役満かどうか（数え役満は含まない）

    public init(id: String, name: String, han: Int, isYakuman: Bool = false) {
        self.id = id
        self.name = name
        self.han = han
        self.isYakuman = isYakuman
    }
}
