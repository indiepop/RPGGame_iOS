import Foundation

struct Equipment: Identifiable, Codable, Equatable {
    let id: UUID
    var slot: EquipmentSlot
    var rarity: Rarity
    var element: Element
    var level: Int
    var adjectives: [Adjective]
    var enhancedLevel: Int
    var baseStats: [StatType: Double]

    init(slot: EquipmentSlot, rarity: Rarity, element: Element, level: Int, adjectives: [Adjective]) {
        self.id = UUID()
        self.slot = slot
        self.rarity = rarity
        self.element = element
        self.level = level
        self.adjectives = adjectives
        self.enhancedLevel = 0
        self.baseStats = slot.baseStats
    }

    /// 装备显示名称："[形容词] [五行] [装备名]"
    var displayName: String {
        let adjPrefix = adjectives.map { $0.displayName }.joined(separator: " ")
        let parts = [adjPrefix, element.rawValue, slot.baseName]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }

    /// 最终属性计算：基础属性 × 等级倍率 × 稀有度倍率 × 强化倍率 × 形容词全局倍率 × 形容词特定倍率
    var finalStats: [StatType: Double] {
        var stats = baseStats
        let levelMultiplier = 1.0 + Double(level) * 0.1
        let rarityMultiplier = rarity.statMultiplier
        let enhanceMultiplier = 1.0 + Double(enhancedLevel) * 0.1

        for (stat, value) in stats {
            stats[stat] = value * levelMultiplier * rarityMultiplier * enhanceMultiplier
        }

        let globalMultiplier = adjectives.reduce(1.0) { $0 * $1.globalMultiplier }
        for (stat, value) in stats {
            stats[stat] = value * globalMultiplier
        }

        for adj in adjectives {
            for (stat, modifier) in adj.statModifiers {
                let current = stats[stat, default: 0]
                stats[stat] = current * modifier
            }
        }

        return stats
    }

    /// 用于 UI 展示的属性摘要
    var statDescription: String {
        finalStats
            .sorted { $0.key.rawValue < $1.key.rawValue }
            .map { "\($0.key.rawValue): \(Int($0.value))" }
            .joined(separator: ", ")
    }

    /// 卖给商店的参考价格：等级基础价 × 稀有度倍率 + 属性加成
    var sellPrice: Int {
        let rarityMultiplier: Double
        switch rarity {
        case .common:    rarityMultiplier = 1
        case .uncommon:  rarityMultiplier = 2.5
        case .rare:      rarityMultiplier = 6
        case .epic:      rarityMultiplier = 15
        case .legendary: rarityMultiplier = 40
        }
        let basePrice = Double(level) * 12.0 * rarityMultiplier
        let statBonus = finalStats.values.reduce(0, +) * 0.6
        return max(1, Int(basePrice + statBonus))
    }
}
