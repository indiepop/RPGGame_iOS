enum StatType: String, Codable, Hashable, CaseIterable {
    case hp = "生命"
    case mp = "魔法"
    case attack = "攻击"
    case defense = "防御"
    case magicDefense = "魔防"
    case speed = "速度"
    case critRate = "暴击率"
    case critDamage = "暴击伤害"
    case dodgeRate = "闪避率"
    case blockRate = "格挡率"
    case damageReflect = "反伤"
    case lifeSteal = "吸血"
}
