import Foundation

struct CombatResult {
    let damage: Double
    let isCritical: Bool
    let isDodged: Bool
    let isBlocked: Bool
    let lifeSteal: Double
    let reflectedDamage: Double
    let message: String
}

enum CombatSystem {
    /// 计算一次攻击伤害
    static func calculateDamage(
        attackerAttack: Double,
        attackerElement: Element,
        attackerCritRate: Double,
        attackerCritDamage: Double,
        attackerLifeSteal: Double,
        defenderDefense: Double,
        defenderElement: Element,
        defenderDodgeRate: Double,
        defenderBlockRate: Double,
        defenderReflect: Double,
        attackerLevel: Int,
        defenderLevel: Int,
        comboMultiplier: Double = 1.0
    ) -> CombatResult {
        // 闪避判定
        if Double.random(in: 0...1) < defenderDodgeRate {
            return CombatResult(
                damage: 0,
                isCritical: false,
                isDodged: true,
                isBlocked: false,
                lifeSteal: 0,
                reflectedDamage: 0,
                message: "闪避!"
            )
        }

        // 基础伤害
        var damage = max(1, attackerAttack - defenderDefense * 0.5)

        // 五行克制
        let elementMultiplier = Element.damageMultiplier(attacker: attackerElement, defender: defenderElement)
        damage *= elementMultiplier

        // 等级差距修正
        let levelGapMultiplier = levelGapDamageMultiplier(attackerLevel: attackerLevel, defenderLevel: defenderLevel)
        damage *= levelGapMultiplier

        // 连招加成
        damage *= comboMultiplier

        // 暴击判定
        let isCritical = Double.random(in: 0...1) < attackerCritRate
        if isCritical {
            damage *= attackerCritDamage
        }

        // 格挡判定
        let isBlocked = Double.random(in: 0...1) < defenderBlockRate
        if isBlocked {
            damage *= 0.5
        }

        damage = Double(Int(damage))

        let lifeSteal = damage * attackerLifeSteal
        let reflectedDamage = damage * defenderReflect

        var messageParts: [String] = []
        if isCritical { messageParts.append("暴击!") }
        if elementMultiplier > 1.0 { messageParts.append("克制!") }
        else if elementMultiplier < 1.0 { messageParts.append("被克!") }
        if isBlocked { messageParts.append("格挡") }

        return CombatResult(
            damage: damage,
            isCritical: isCritical,
            isDodged: false,
            isBlocked: isBlocked,
            lifeSteal: lifeSteal,
            reflectedDamage: reflectedDamage,
            message: messageParts.joined(separator: " ")
        )
    }

    /// 玩家攻击怪物（使用玩家总属性）
    static func playerAttack(player: Player, monster: Monster, comboMultiplier: Double = 1.0) -> CombatResult {
        let stats = player.totalStats
        return calculateDamage(
            attackerAttack: stats[.attack, default: 0],
            attackerElement: player.attackElement,
            attackerCritRate: stats[.critRate, default: 0],
            attackerCritDamage: stats[.critDamage, default: 1.5],
            attackerLifeSteal: stats[.lifeSteal, default: 0],
            defenderDefense: monster.defense,
            defenderElement: monster.element,
            defenderDodgeRate: 0,
            defenderBlockRate: 0,
            defenderReflect: 0,
            attackerLevel: player.level,
            defenderLevel: monster.level,
            comboMultiplier: comboMultiplier
        )
    }

    /// 怪物攻击玩家
    static func monsterAttack(monster: Monster, player: Player) -> CombatResult {
        let stats = player.totalStats
        return calculateDamage(
            attackerAttack: monster.attack,
            attackerElement: monster.element,
            attackerCritRate: 0.05,
            attackerCritDamage: 1.5,
            attackerLifeSteal: 0,
            defenderDefense: stats[.defense, default: 0],
            defenderElement: player.attackElement,
            defenderDodgeRate: stats[.dodgeRate, default: 0],
            defenderBlockRate: stats[.blockRate, default: 0],
            defenderReflect: stats[.damageReflect, default: 0],
            attackerLevel: monster.level,
            defenderLevel: player.level
        )
    }

    /// 等级差距对伤害的修正（攻击方等级低于防守方时惩罚）
    static func levelGapDamageMultiplier(attackerLevel: Int, defenderLevel: Int) -> Double {
        let gap = defenderLevel - attackerLevel
        if gap >= 10 { return 0.3 }
        if gap >= 7 { return 0.5 }
        if gap >= 4 { return 0.7 }
        if gap >= 1 { return 0.85 }
        if gap <= -10 { return 1.5 }
        if gap <= -7 { return 1.3 }
        if gap <= -4 { return 1.15 }
        if gap <= -1 { return 1.05 }
        return 1.0
    }

    /// 击杀奖励倍率（玩家等级低于怪物等级时加成）
    static func rewardMultiplier(playerLevel: Int, monsterLevel: Int) -> Double {
        let gap = monsterLevel - playerLevel
        if gap >= 10 { return 3.0 }
        if gap >= 7 { return 2.0 }
        if gap >= 4 { return 1.5 }
        if gap >= 1 { return 1.2 }
        return 1.0
    }

    /// 怪物威胁等级（用于 UI 警告标识）
    static func threatLevel(playerLevel: Int, monsterLevel: Int) -> ThreatLevel {
        let gap = monsterLevel - playerLevel
        if gap >= 5 { return .deadly }
        if gap >= 3 { return .dangerous }
        if gap >= 1 { return .caution }
        if gap <= -5 { return .safe }
        return .normal
    }

    enum ThreatLevel {
        case safe, normal, caution, dangerous, deadly

        var displayText: String {
            switch self {
            case .safe: return "安全"
            case .normal: return "普通"
            case .caution: return "小心"
            case .dangerous: return "危险"
            case .deadly: return "致命"
            }
        }

        var colorName: String {
            switch self {
            case .safe: return "绿色"
            case .normal: return "白色"
            case .caution: return "黄色"
            case .dangerous: return "橙色"
            case .deadly: return "红色"
            }
        }
    }
}
