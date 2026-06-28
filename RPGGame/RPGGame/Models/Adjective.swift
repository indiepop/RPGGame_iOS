struct Adjective: Hashable, Codable, Identifiable {
    let id: String
    let displayName: String
    let category: Category
    /// 全局属性倍率（如破烂的 -30% 则为 0.7）
    let globalMultiplier: Double
    /// 特定属性倍率
    let statModifiers: [StatType: Double]
    let element: Element?
    let incompatible: [String]
    let minRarity: Rarity?
    let specialDescription: String?

    enum Category: String, Codable {
        case quality, elemental, combat, special, fun
    }

    /// 检查两个形容词是否冲突
    func conflicts(with other: Adjective) -> Bool {
        incompatible.contains(other.id) || other.incompatible.contains(id)
    }
}

// MARK: - 形容词词库
extension Adjective {
    static let allAdjectives: [Adjective] = qualityAdjectives
        + elementalAdjectives
        + combatAdjectives
        + specialAdjectives
        + funAdjectives

    static let qualityAdjectives: [Adjective] = [
        Adjective(id: "tattered", displayName: "破烂的", category: .quality,
                  globalMultiplier: 0.7, statModifiers: [:], element: nil,
                  incompatible: ["perfect", "flawless", "divine"], minRarity: .common,
                  specialDescription: "全属性 -30%"),
        Adjective(id: "rusty", displayName: "生锈的", category: .quality,
                  globalMultiplier: 0.8, statModifiers: [:], element: nil,
                  incompatible: ["perfect", "flawless", "divine"], minRarity: .common,
                  specialDescription: "属性 -20%"),
        Adjective(id: "worn", displayName: "磨损的", category: .quality,
                  globalMultiplier: 0.9, statModifiers: [:], element: nil,
                  incompatible: ["perfect", "flawless", "divine"], minRarity: .common,
                  specialDescription: "属性 -10%"),
        Adjective(id: "common_quality", displayName: "普通的", category: .quality,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .common,
                  specialDescription: nil),
        Adjective(id: "clean", displayName: "干净的", category: .quality,
                  globalMultiplier: 1.05, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "属性 +5%"),
        Adjective(id: "fine", displayName: "精致的", category: .quality,
                  globalMultiplier: 1.1, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "属性 +10%"),
        Adjective(id: "perfect", displayName: "完美的", category: .quality,
                  globalMultiplier: 1.2, statModifiers: [:], element: nil,
                  incompatible: ["ancient", "tattered", "rusty", "worn"], minRarity: .rare,
                  specialDescription: "属性 +20%"),
        Adjective(id: "flawless", displayName: "无瑕的", category: .quality,
                  globalMultiplier: 1.3, statModifiers: [:], element: nil,
                  incompatible: ["tattered", "rusty", "worn"], minRarity: .epic,
                  specialDescription: "属性 +30%"),
        Adjective(id: "divine", displayName: "神造的", category: .quality,
                  globalMultiplier: 1.4, statModifiers: [:], element: nil,
                  incompatible: ["tattered", "rusty", "worn"], minRarity: .legendary,
                  specialDescription: "属性 +40%")
    ]

    static let elementalAdjectives: [Adjective] = [
        Adjective(id: "burning", displayName: "燃烧的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.1], element: .fire,
                  incompatible: ["frozen"], minRarity: .uncommon,
                  specialDescription: "附加火伤害"),
        Adjective(id: "frozen", displayName: "冰冻的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.05], element: .water,
                  incompatible: ["burning"], minRarity: .uncommon,
                  specialDescription: "附加冰伤害，减速"),
        Adjective(id: "thunder", displayName: "雷霆的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.critRate: 0.1], element: .metal,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "附加雷伤害，麻痹"),
        Adjective(id: "toxic", displayName: "剧毒的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.08], element: .wood,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "附加毒伤害，持续掉血"),
        Adjective(id: "corrosive", displayName: "腐蚀的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.05], element: .earth,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "降低敌人防御"),
        Adjective(id: "holy", displayName: "圣光的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.1], element: .fire,
                  incompatible: ["shadow"], minRarity: .epic,
                  specialDescription: "对亡灵额外伤害"),
        Adjective(id: "shadow", displayName: "暗影的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.lifeSteal: 0.1], element: .water,
                  incompatible: ["holy"], minRarity: .epic,
                  specialDescription: "附加暗伤害，吸血"),
        Adjective(id: "hurricane", displayName: "飓风的", category: .elemental,
                  globalMultiplier: 1.0, statModifiers: [.speed: 1.1], element: .wood,
                  incompatible: [], minRarity: .epic,
                  specialDescription: "附加风伤害，击退")
    ]

    static let combatAdjectives: [Adjective] = [
        Adjective(id: "sharp", displayName: "锋利的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.critRate: 0.15], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "暴击率 +15%"),
        Adjective(id: "heavy", displayName: "沉重的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.2, .speed: 0.9], element: nil,
                  incompatible: ["light"], minRarity: .uncommon,
                  specialDescription: "攻击+20%，速度-10%"),
        Adjective(id: "light", displayName: "轻盈的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.speed: 1.2, .attack: 0.95], element: nil,
                  incompatible: ["heavy"], minRarity: .uncommon,
                  specialDescription: "速度+20%，攻击-5%"),
        Adjective(id: "sturdy", displayName: "坚固的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.defense: 1.25], element: nil,
                  incompatible: ["fragile"], minRarity: .uncommon,
                  specialDescription: "防御+25%"),
        Adjective(id: "fragile", displayName: "脆弱的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.defense: 0.8, .attack: 1.15], element: nil,
                  incompatible: ["sturdy"], minRarity: .uncommon,
                  specialDescription: "防御-20%，攻击+15%"),
        Adjective(id: "vampiric", displayName: "吸血的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.lifeSteal: 0.1], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "攻击回复10%伤害的生命"),
        Adjective(id: "armor_piercing", displayName: "破甲的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.15], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "无视敌人30%防御"),
        Adjective(id: "penetrating", displayName: "穿透的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.critRate: 0.1], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "攻击无视闪避"),
        Adjective(id: "reflective", displayName: "反弹的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.damageReflect: 0.15], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "反弹15%受到伤害"),
        Adjective(id: "evasive", displayName: "闪避的", category: .combat,
                  globalMultiplier: 1.0, statModifiers: [.dodgeRate: 0.2], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "闪避率 +20%")
    ]

    static let specialAdjectives: [Adjective] = [
        Adjective(id: "ancient", displayName: "古老的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: ["perfect"], minRarity: .rare,
                  specialDescription: "随机属性 ±50%波动"),
        Adjective(id: "cursed", displayName: "诅咒的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: ["blessed", "sacred"], minRarity: .rare,
                  specialDescription: "某项+50%，另一项-30%"),
        Adjective(id: "blessed", displayName: "祝福的", category: .special,
                  globalMultiplier: 1.1, statModifiers: [:], element: nil,
                  incompatible: ["cursed", "demonic"], minRarity: .epic,
                  specialDescription: "全属性+10%"),
        Adjective(id: "sacred", displayName: "神圣的", category: .special,
                  globalMultiplier: 1.15, statModifiers: [:], element: nil,
                  incompatible: ["cursed", "demonic"], minRarity: .legendary,
                  specialDescription: "全属性+15%，亡灵伤害+"),
        Adjective(id: "demonic", displayName: "恶魔的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.3, .defense: 0.9], element: nil,
                  incompatible: ["sacred", "blessed"], minRarity: .epic,
                  specialDescription: "攻击+30%，防御-10%"),
        Adjective(id: "draconic", displayName: "龙族的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.2], element: .fire,
                  incompatible: [], minRarity: .legendary,
                  specialDescription: "火抗+50%，攻击+20%"),
        Adjective(id: "elven", displayName: "精灵的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.speed: 1.3, .mp: 1.2], element: .wood,
                  incompatible: [], minRarity: .epic,
                  specialDescription: "速度+30%，魔法+20%"),
        Adjective(id: "dwarven", displayName: "矮人的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.defense: 1.3, .hp: 1.2], element: .earth,
                  incompatible: [], minRarity: .epic,
                  specialDescription: "防御+30%，生命+20%"),
        Adjective(id: "undead", displayName: "亡灵的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.lifeSteal: 0.2, .hp: 0.9], element: .water,
                  incompatible: ["holy"], minRarity: .epic,
                  specialDescription: "攻击吸血+20%，生命-10%"),
        Adjective(id: "titan", displayName: "泰坦的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [.hp: 1.5, .attack: 1.1], element: .earth,
                  incompatible: [], minRarity: .legendary,
                  specialDescription: "生命+50%，攻击+10%"),
        Adjective(id: "astral", displayName: "星辰的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [:], element: .metal,
                  incompatible: [], minRarity: .legendary,
                  specialDescription: "夜间全属性+20%"),
        Adjective(id: "temporal", displayName: "时空的", category: .special,
                  globalMultiplier: 1.0, statModifiers: [:], element: .water,
                  incompatible: [], minRarity: .legendary,
                  specialDescription: "技能冷却-20%")
    ]

    static let funAdjectives: [Adjective] = [
        Adjective(id: "smelly", displayName: "臭烘烘的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .common,
                  specialDescription: "敌人攻击你时10%几率呕吐"),
        Adjective(id: "slippery", displayName: "滑溜溜的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [.dodgeRate: 0.05], element: nil,
                  incompatible: [], minRarity: .common,
                  specialDescription: "被攻击时5%几率闪避"),
        Adjective(id: "singing", displayName: "会唱歌的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "装备时播放随机音效"),
        Adjective(id: "chatty", displayName: "话痨的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "战斗时随机弹出吐槽文字"),
        Adjective(id: "tsundere", displayName: "傲娇的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "属性随机波动，拒绝被强化"),
        Adjective(id: "chuuni", displayName: "中二的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [.attack: 1.1], element: nil,
                  incompatible: [], minRarity: .rare,
                  specialDescription: "攻击时喊出随机技能名"),
        Adjective(id: "gluttonous", displayName: "吃货的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .uncommon,
                  specialDescription: "击杀敌人时恢复饱食度"),
        Adjective(id: "lost", displayName: "路痴的", category: .fun,
                  globalMultiplier: 1.0, statModifiers: [:], element: nil,
                  incompatible: [], minRarity: .common,
                  specialDescription: "小地图偶尔显示错误方向")
    ]
}
