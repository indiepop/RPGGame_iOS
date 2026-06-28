import Foundation
import Combine

class Player: ObservableObject, Identifiable {
    let id: UUID
    @Published var name: String
    @Published var level: Int
    @Published var exp: Int
    @Published var expToNextLevel: Int
    @Published var hp: Double
    @Published var maxHp: Double
    @Published var mp: Double
    @Published var maxMp: Double
    @Published var baseAttack: Double
    @Published var baseDefense: Double
    @Published var baseMagicDefense: Double
    @Published var baseSpeed: Double
    @Published var baseCritRate: Double
    @Published var equipped: [EquipmentSlot: Equipment]
    @Published var inventory: [Equipment]
    @Published var gold: Int
    @Published var position: CGPoint
    @Published var characterTemplate: CharacterTemplate
    @Published var appearance: CharacterAppearance
    @Published var lastPlayTime: Date
    @Published var totalPlayTime: TimeInterval

    init(
        id: UUID = UUID(),
        name: String = "勇者",
        level: Int = 1,
        characterTemplate: CharacterTemplate = .warrior,
        appearance: CharacterAppearance? = nil,
        lastPlayTime: Date = Date(),
        totalPlayTime: TimeInterval = 0
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.exp = 0
        self.expToNextLevel = Player.expRequired(for: level)
        self.characterTemplate = characterTemplate
        self.appearance = appearance ?? characterTemplate.defaultAppearance
        let initialMaxHp = 100 + Double(level - 1) * 20
        let initialMaxMp = 50 + Double(level - 1) * 10
        self.maxHp = initialMaxHp
        self.hp = initialMaxHp
        self.maxMp = initialMaxMp
        self.mp = initialMaxMp
        self.baseAttack = 20 + Double(level - 1) * 5
        self.baseDefense = 10 + Double(level - 1) * 3
        self.baseMagicDefense = 5 + Double(level - 1) * 2
        self.baseSpeed = 100 + Double(level - 1) * 2
        self.baseCritRate = 0.05
        self.equipped = [:]
        self.inventory = []
        self.gold = 0
        self.position = CGPoint(x: 0, y: 0)
        self.lastPlayTime = lastPlayTime
        self.totalPlayTime = totalPlayTime
    }

    /// 从存档数据恢复玩家
    convenience init(saveData: SaveData) {
        self.init(
            id: saveData.id,
            name: saveData.playerName,
            level: saveData.playerLevel,
            characterTemplate: saveData.characterTemplate,
            appearance: saveData.appearance,
            lastPlayTime: saveData.lastPlayTime,
            totalPlayTime: saveData.totalPlayTime
        )
        self.exp = saveData.playerExp
        self.expToNextLevel = Player.expRequired(for: saveData.playerLevel)
        self.maxHp = saveData.playerMaxHp
        self.hp = saveData.playerHp
        self.maxMp = saveData.playerMaxMp
        self.mp = saveData.playerMp
        self.baseAttack = saveData.baseAttack
        self.baseDefense = saveData.baseDefense
        self.baseMagicDefense = saveData.baseMagicDefense
        self.baseSpeed = saveData.baseSpeed
        self.baseCritRate = saveData.baseCritRate
        self.gold = saveData.playerGold
        self.position = saveData.playerPosition
        self.equipped = saveData.equipped
        self.inventory = saveData.inventory
    }

    /// 生成存档数据
    var saveData: SaveData {
        SaveData(
            id: id,
            playerName: name,
            playerLevel: level,
            playerExp: exp,
            playerHp: hp,
            playerMaxHp: maxHp,
            playerMp: mp,
            playerMaxMp: maxMp,
            baseAttack: baseAttack,
            baseDefense: baseDefense,
            baseMagicDefense: baseMagicDefense,
            baseSpeed: baseSpeed,
            baseCritRate: baseCritRate,
            playerGold: gold,
            playerPosition: position,
            equipped: equipped,
            inventory: inventory,
            characterTemplate: characterTemplate,
            appearance: appearance,
            lastPlayTime: lastPlayTime,
            totalPlayTime: totalPlayTime
        )
    }

    /// 升级所需经验
    static func expRequired(for level: Int) -> Int {
        100 * level * level
    }

    /// 穿戴装备
    func equip(_ item: Equipment) {
        if let existing = equipped[item.slot] {
            inventory.append(existing)
        }
        equipped[item.slot] = item
        if let index = inventory.firstIndex(where: { $0.id == item.id }) {
            inventory.remove(at: index)
        }
        recalculateStats()
    }

    /// 卸下装备
    func unequip(slot: EquipmentSlot) {
        guard let item = equipped[slot] else { return }
        inventory.append(item)
        equipped.removeValue(forKey: slot)
        recalculateStats()
    }

    /// 重新计算最大生命/魔法上限（保留当前百分比）
    func recalculateStats() {
        let stats = totalStats
        let newMaxHp = stats[.hp, default: 100]
        let newMaxMp = stats[.mp, default: 50]
        let hpRatio = maxHp > 0 ? hp / maxHp : 1.0
        let mpRatio = maxMp > 0 ? mp / maxMp : 1.0
        maxHp = newMaxHp
        maxMp = newMaxMp
        hp = min(hpRatio * maxHp, maxHp)
        mp = min(mpRatio * maxMp, maxMp)
    }

    /// 总属性 = 基础属性 + 所有装备属性
    var totalStats: [StatType: Double] {
        var stats: [StatType: Double] = [
            .hp: 100 + Double(level - 1) * 20,
            .mp: 50 + Double(level - 1) * 10,
            .attack: baseAttack,
            .defense: baseDefense,
            .magicDefense: baseMagicDefense,
            .speed: baseSpeed,
            .critRate: baseCritRate,
            .critDamage: 1.5,
            .dodgeRate: 0,
            .blockRate: 0,
            .damageReflect: 0,
            .lifeSteal: 0
        ]
        for equipment in equipped.values {
            for (stat, value) in equipment.finalStats {
                stats[stat, default: 0] += value
            }
        }
        return stats
    }

    /// 当前攻击五行属性，默认取武器五行，无武器则默认为金
    var attackElement: Element {
        equipped[.weapon]?.element ?? .metal
    }

    /// 增加经验，升级时自动提升基础属性
    func gainExp(_ amount: Int) {
        var remaining = amount
        while remaining > 0 {
            let needed = expToNextLevel - exp
            if remaining >= needed {
                remaining -= needed
                exp = 0
                levelUp()
            } else {
                exp += remaining
                remaining = 0
            }
        }
    }

    private func levelUp() {
        level += 1
        expToNextLevel = Player.expRequired(for: level)
        baseAttack += 5
        baseDefense += 3
        baseMagicDefense += 2
        baseSpeed += 2
        let hpBonus = 20.0
        let mpBonus = 10.0
        maxHp += hpBonus
        maxMp += mpBonus
        hp = maxHp
        mp = maxMp
    }
}

/// 存档数据结构
struct SaveData: Codable {
    let id: UUID
    var playerName: String
    var playerLevel: Int
    var playerExp: Int
    var playerHp: Double
    var playerMaxHp: Double
    var playerMp: Double
    var playerMaxMp: Double
    var baseAttack: Double
    var baseDefense: Double
    var baseMagicDefense: Double
    var baseSpeed: Double
    var baseCritRate: Double
    var playerGold: Int
    var playerPosition: CGPoint
    var equipped: [EquipmentSlot: Equipment]
    var inventory: [Equipment]
    var characterTemplate: CharacterTemplate
    var appearance: CharacterAppearance
    var lastPlayTime: Date
    var totalPlayTime: TimeInterval
}

// 让 CGPoint 支持 Codable
extension CGPoint: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let x = try container.decode(CGFloat.self, forKey: .x)
        let y = try container.decode(CGFloat.self, forKey: .y)
        self.init(x: x, y: y)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(x, forKey: .x)
        try container.encode(y, forKey: .y)
    }

    private enum CodingKeys: String, CodingKey {
        case x, y
    }
}

