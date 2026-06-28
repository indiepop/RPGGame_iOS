import Foundation

struct Monster: Identifiable {
    let id = UUID()
    var name: String
    var level: Int
    var hp: Double
    var maxHp: Double
    var attack: Double
    var defense: Double
    var speed: Double
    var element: Element
    var aiType: AIType
    var position: CGPoint
    var state: State
    var spawnPosition: CGPoint
    var detectionRadius: CGFloat
    var attackRadius: CGFloat
    var patrolRadius: CGFloat
    var attackCooldown: Double
    var lastAttackTime: Double
    var baseExp: Int
    var baseGold: Int

    enum AIType {
        case passive
        case aggressive
        case fleeWhenLow
        case boss
    }

    enum State {
        case patrolling
        case chasing
        case attacking
        case returning
        case dead
    }

    var isDead: Bool { hp <= 0 }

    /// 根据等级和类型创建怪物，自动生成名称
    static func create(name: String? = nil, level: Int, element: Element, aiType: AIType, position: CGPoint) -> Monster {
        let levelMultiplier = 1.0 + Double(level - 1) * 0.15
        let finalName = name ?? randomName(for: aiType, element: element)
        return Monster(
            name: finalName,
            level: level,
            hp: 50 * levelMultiplier,
            maxHp: 50 * levelMultiplier,
            attack: 10 * levelMultiplier,
            defense: 5 * levelMultiplier,
            speed: 60 + Double(level) * 2,
            element: element,
            aiType: aiType,
            position: position,
            state: .patrolling,
            spawnPosition: position,
            detectionRadius: aiType == .boss ? 400 : 250,
            attackRadius: aiType == .boss ? 80 : 50,
            patrolRadius: aiType == .boss ? 300 : 150,
            attackCooldown: aiType == .boss ? 1.5 : 1.0,
            lastAttackTime: 0,
            baseExp: 20 * level,
            baseGold: 5 * level
        )
    }

    private static func randomName(for aiType: AIType, element: Element) -> String {
        let prefix: [String]
        switch element {
        case .metal: prefix = ["铁甲", "雷霆", "锐利"]
        case .wood: prefix = ["丛林", "毒藤", "苍翠"]
        case .water: prefix = ["冰霜", "幽泉", "深海"]
        case .fire: prefix = ["烈焰", "熔岩", "灼热"]
        case .earth: prefix = ["岩石", "沙尘", "坚固"]
        }

        let base: [String]
        switch aiType {
        case .passive: base = ["史莱姆", "软泥怪", "蘑菇精"]
        case .aggressive: base = ["哥布林", "骷髅兵", "兽人"]
        case .fleeWhenLow: base = ["野狼", "迅豹", "狡狐"]
        case .boss: base = ["巨龙", "魔王", "黑暗骑士"]
        }

        return prefix.randomElement()! + base.randomElement()!
    }
}
