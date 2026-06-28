import Foundation

enum EquipmentSystem {
    /// 计算五行套装加成：2件 +10%，4件 +25%，6件 +50%
    static func elementSetBonus(equipped: [EquipmentSlot: Equipment]) -> [Element: Double] {
        var counts: [Element: Int] = [:]
        for item in equipped.values {
            counts[item.element, default: 0] += 1
        }

        var bonuses: [Element: Double] = [:]
        for (element, count) in counts {
            if count >= 6 {
                bonuses[element] = 0.5
            } else if count >= 4 {
                bonuses[element] = 0.25
            } else if count >= 2 {
                bonuses[element] = 0.10
            }
        }
        return bonuses
    }

    /// 装备同五行件数
    static func elementSetCount(equipped: [EquipmentSlot: Equipment], element: Element) -> Int {
        equipped.values.filter { $0.element == element }.count
    }
}
