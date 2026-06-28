import Foundation

enum SkillEffect {
    case heavyStrike      // 单体高伤 + 击退
    case whirlwind        // 范围 AOE
    case charge           // 向前突进
    case elementalBurst   // 元素特殊技：护盾 / 治疗 / 爆发等
}

struct Skill: Identifiable, Hashable {
    let id: String
    let name: String
    let effect: SkillEffect
    let cooldown: TimeInterval
    let damageMultiplier: Double
    let description: String
}

extension Skill {
    /// 根据五行返回4个完全不同的技能
    static func skillSet(for element: Element) -> [Skill] {
        switch element {
        case .metal:
            return [
                Skill(id: "metal_pierce", name: "穿刺", effect: .heavyStrike, cooldown: 3, damageMultiplier: 1.6, description: "金属穿刺，高伤害"),
                Skill(id: "metal_whirl", name: "回旋", effect: .whirlwind, cooldown: 5, damageMultiplier: 1.3, description: "金属回旋斩"),
                Skill(id: "metal_charge", name: "冲锋", effect: .charge, cooldown: 8, damageMultiplier: 1.4, description: "向前冲锋"),
                Skill(id: "metal_shield", name: "盾墙", effect: .elementalBurst, cooldown: 12, damageMultiplier: 0, description: "金属护盾，减伤")
            ]
        case .wood:
            return [
                Skill(id: "wood_sting", name: "毒刺", effect: .heavyStrike, cooldown: 3, damageMultiplier: 1.4, description: "剧毒刺击"),
                Skill(id: "wood_vine", name: "藤扫", effect: .whirlwind, cooldown: 5, damageMultiplier: 1.2, description: "藤蔓横扫"),
                Skill(id: "wood_dash", name: "自然突", effect: .charge, cooldown: 8, damageMultiplier: 1.3, description: "自然突进"),
                Skill(id: "wood_heal", name: "治愈", effect: .elementalBurst, cooldown: 15, damageMultiplier: 0, description: "回复生命")
            ]
        case .water:
            return [
                Skill(id: "water_ice", name: "冰锥", effect: .heavyStrike, cooldown: 3, damageMultiplier: 1.5, description: "冰锥穿刺"),
                Skill(id: "water_frost", name: "冰环", effect: .whirlwind, cooldown: 5, damageMultiplier: 1.2, description: "冰霜之环"),
                Skill(id: "water_blink", name: "瞬步", effect: .charge, cooldown: 8, damageMultiplier: 1.2, description: "水形瞬步"),
                Skill(id: "water_armor", name: "冰甲", effect: .elementalBurst, cooldown: 12, damageMultiplier: 0, description: "寒冰护甲")
            ]
        case .fire:
            return [
                Skill(id: "fire_ball", name: "火球", effect: .heavyStrike, cooldown: 3, damageMultiplier: 1.6, description: "爆裂火球"),
                Skill(id: "fire_storm", name: "烈焰", effect: .whirlwind, cooldown: 5, damageMultiplier: 1.4, description: "烈焰风暴"),
                Skill(id: "fire_dash", name: "炎突", effect: .charge, cooldown: 8, damageMultiplier: 1.4, description: "火焰突进"),
                Skill(id: "fire_burst", name: "爆发", effect: .elementalBurst, cooldown: 12, damageMultiplier: 2.0, description: "火焰爆发")
            ]
        case .earth:
            return [
                Skill(id: "earth_slam", name: "重击", effect: .heavyStrike, cooldown: 3, damageMultiplier: 1.7, description: "大地重击"),
                Skill(id: "earth_fissure", name: "地裂", effect: .whirlwind, cooldown: 5, damageMultiplier: 1.3, description: "地裂横扫"),
                Skill(id: "earth_charge", name: "岩冲", effect: .charge, cooldown: 8, damageMultiplier: 1.5, description: "岩石冲锋"),
                Skill(id: "earth_petrify", name: "石化", effect: .elementalBurst, cooldown: 12, damageMultiplier: 1.0, description: "石化护甲")
            ]
        }
    }
}

struct SkillCooldownState {
    var lastUsedTime: TimeInterval = 0

    mutating func markUsed(currentTime: TimeInterval) {
        lastUsedTime = currentTime
    }

    func remainingCooldown(currentTime: TimeInterval, cooldown: TimeInterval) -> TimeInterval {
        max(0, cooldown - (currentTime - lastUsedTime))
    }

    func isReady(currentTime: TimeInterval, cooldown: TimeInterval) -> Bool {
        remainingCooldown(currentTime: currentTime, cooldown: cooldown) <= 0
    }
}
