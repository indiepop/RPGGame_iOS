import Foundation

enum ComboTier: Equatable {
    case normal
    case doubleStrike
    case tripleSlash
    case skill(knockback: CGFloat)

    var damageMultiplier: Double {
        switch self {
        case .normal: return 1.0
        case .doubleStrike: return 1.5
        case .tripleSlash: return 2.0
        case .skill: return 1.0 // 技能倍率由外部传入
        }
    }

    var displayName: String {
        switch self {
        case .normal: return ""
        case .doubleStrike: return "二连击!"
        case .tripleSlash: return "三连斩!!"
        case .skill: return ""
        }
    }

    var knockback: CGFloat {
        switch self {
        case .normal: return 10
        case .doubleStrike: return 20
        case .tripleSlash: return 60
        case .skill(let kb): return kb
        }
    }
}

/// 追踪玩家攻击连招
final class ComboTracker {
    private(set) var count: Int = 0
    private(set) var lastAttackTime: TimeInterval = 0
    let window: TimeInterval = GameConstants.maxComboTime

    /// 注册一次攻击，返回当前触发的连招等级
    func registerAttack(currentTime: TimeInterval) -> ComboTier {
        if currentTime - lastAttackTime > window {
            count = 1
        } else {
            count += 1
        }
        lastAttackTime = currentTime

        switch count {
        case 1:
            return .normal
        case 2:
            return .doubleStrike
        case 3:
            let tier: ComboTier = .tripleSlash
            count = 0 // 三连后重置
            return tier
        default:
            count = 1
            return .normal
        }
    }

    /// 距离下一次攻击超时还剩多少时间
    func remainingTime(currentTime: TimeInterval) -> TimeInterval {
        max(0, window - (currentTime - lastAttackTime))
    }

    /// 当前是否处于可续招状态
    func canContinue(currentTime: TimeInterval) -> Bool {
        count > 0 && currentTime - lastAttackTime <= window
    }
}
