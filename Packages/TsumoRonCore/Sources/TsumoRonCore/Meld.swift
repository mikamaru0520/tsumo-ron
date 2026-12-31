/// 面子の種類
public enum MeldType: Sendable {
    case shuntsu  // 順子
    case koutsu   // 刻子
}

/// 面子
public struct Meld: Sendable, Hashable {
    public let tiles: [Tile]
    public let type: MeldType
    public let isCalled: Bool  // 鳴いて作った面子か

    public init(tiles: [Tile], type: MeldType, isCalled: Bool = false) {
        self.tiles = tiles
        self.type = type
        self.isCalled = isCalled
    }

    /// 順子を作成（同じ種類の連続する3枚）
    public static func shuntsu(_ tile1: Tile, _ tile2: Tile, _ tile3: Tile) -> Meld {
        Meld(tiles: [tile1, tile2, tile3], type: .shuntsu)
    }

    /// 刻子を作成（同じ牌3枚）
    public static func koutsu(_ tile: Tile) -> Meld {
        Meld(tiles: [tile, tile, tile], type: .koutsu)
    }

    /// ポンして作った刻子を作成
    public static func pon(_ tile: Tile) -> Meld {
        Meld(tiles: [tile, tile, tile], type: .koutsu, isCalled: true)
    }
}
