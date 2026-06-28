enum EquipmentSlot: String, CaseIterable, Codable, Identifiable {
    case helmet = "头饰"
    case necklace = "项链"
    case weapon = "武器"
    case armor = "衣服"
    case pants = "裤子"
    case boots = "鞋子"
    case ring = "戒指"

    var id: String { rawValue }

    /// 装备槽位对应的基础属性模板
    var baseStats: [StatType: Double] {
        switch self {
        case .helmet:
            return [.defense: 10, .magicDefense: 5]
        case .necklace:
            return [.hp: 20, .mp: 10]
        case .weapon:
            return [.attack: 25]
        case .armor:
            return [.defense: 20, .hp: 15]
        case .pants:
            return [.defense: 10, .speed: 5, .hp: 10]
        case .boots:
            return [.speed: 15, .dodgeRate: 0.05, .defense: 5]
        case .ring:
            return [.attack: 5, .defense: 5, .hp: 10, .mp: 10]
        }
    }

    /// 装备槽位对应的示例名称
    var baseName: String {
        switch self {
        case .helmet: return "头盔"
        case .necklace: return "项链"
        case .weapon: return "长剑"
        case .armor: return "铠甲"
        case .pants: return "护腿"
        case .boots: return "战靴"
        case .ring: return "戒指"
        }
    }
}
