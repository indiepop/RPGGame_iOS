import Foundation

enum EquipmentGenerator {
    /// 生成一件装备
    static func generate(
        slot: EquipmentSlot? = nil,
        rarity: Rarity? = nil,
        element: Element? = nil,
        level: Int = 1,
        adjectives: [Adjective]? = nil
    ) -> Equipment {
        let finalSlot = slot ?? EquipmentSlot.allCases.randomElement()!
        let finalRarity = rarity ?? Rarity.random()
        let finalElement = element ?? Element.allCases.randomElement()!
        let finalAdjectives = adjectives ?? randomAdjectives(for: finalRarity)

        return Equipment(
            slot: finalSlot,
            rarity: finalRarity,
            element: finalElement,
            level: level,
            adjectives: finalAdjectives
        )
    }

    /// 随机生成指定数量的形容词，遵守冲突规则
    static func randomAdjectives(for rarity: Rarity) -> [Adjective] {
        let count = Int.random(in: rarity.minAdjectives...rarity.maxAdjectives)
        guard count > 0 else { return [] }

        let candidates = Adjective.allAdjectives.filter { adj in
            guard let minRarity = adj.minRarity else { return true }
            return rarity >= minRarity
        }.shuffled()

        var selected: [Adjective] = []
        for adj in candidates where selected.count < count {
            let hasConflict = selected.contains { adj.conflicts(with: $0) }
            if !hasConflict {
                selected.append(adj)
            }
        }

        return selected
    }

    /// 根据怪物等级和类型生成掉落装备
    static func generateDrop(monsterLevel: Int, monsterElement: Element) -> Equipment {
        let rarity = Rarity.random()
        let slot = EquipmentSlot.allCases.randomElement()!
        let element = Bool.random() ? monsterElement : Element.allCases.randomElement()!
        let level = max(1, monsterLevel + Int.random(in: -2...2))
        return generate(slot: slot, rarity: rarity, element: element, level: level)
    }

    /// 生成一组初始装备，用于测试或新角色
    static func generateStarterSet(level: Int = 1) -> [Equipment] {
        EquipmentSlot.allCases.map { slot in
            generate(slot: slot, rarity: .common, element: .metal, level: level)
        }
    }
}
