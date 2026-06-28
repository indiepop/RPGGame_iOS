import Foundation
import UIKit

/// 人物模板：决定默认外观风格和基础倾向
enum CharacterTemplate: String, CaseIterable, Codable, Identifiable {
    case warrior = "战士"
    case mage = "法师"
    case ranger = "游侠"
    case rogue = "刺客"

    var id: String { rawValue }

    /// 模板默认外观
    var defaultAppearance: CharacterAppearance {
        switch self {
        case .warrior:
            return CharacterAppearance(
                skinColor: .medium,
                hairColor: .brown,
                eyeColor: .brown,
                expression: .determined,
                muscleLevel: .muscular
            )
        case .mage:
            return CharacterAppearance(
                skinColor: .light,
                hairColor: .white,
                eyeColor: .blue,
                expression: .serious,
                muscleLevel: .slim
            )
        case .ranger:
            return CharacterAppearance(
                skinColor: .tan,
                hairColor: .blonde,
                eyeColor: .green,
                expression: .smile,
                muscleLevel: .normal
            )
        case .rogue:
            return CharacterAppearance(
                skinColor: .pale,
                hairColor: .black,
                eyeColor: .red,
                expression: .angry,
                muscleLevel: .slim
            )
        }
    }

    /// 模板描述
    var description: String {
        switch self {
        case .warrior:
            return "近战勇者，高生命高防御"
        case .mage:
            return "远程施法者，掌控元素之力"
        case .ranger:
            return "敏捷射手，擅长游击"
        case .rogue:
            return "暗影刺客，爆发与闪避"
        }
    }

    /// 模板图标颜色
    var themeColor: String {
        switch self {
        case .warrior: return "🔥"
        case .mage: return "❄️"
        case .ranger: return "🍃"
        case .rogue: return "🌑"
        }
    }
}

/// 人物外观细节：肤色、发色、瞳色、表情、肌肉程度
struct CharacterAppearance: Codable, Equatable {
    var skinColor: SkinColor
    var hairColor: HairColor
    var eyeColor: EyeColor
    var expression: Expression
    var muscleLevel: MuscleLevel

    enum SkinColor: String, Codable, CaseIterable, Identifiable {
        case light = "白皙"
        case medium = "自然"
        case tan = "小麦"
        case dark = "深褐"
        case pale = "苍白"
        case bronze = "古铜"

        var id: String { rawValue }

        var uiColor: UIColor {
            switch self {
            case .light: return UIColor(red: 1.0, green: 0.9, blue: 0.82, alpha: 1.0)
            case .medium: return UIColor(red: 0.95, green: 0.78, blue: 0.65, alpha: 1.0)
            case .tan: return UIColor(red: 0.85, green: 0.65, blue: 0.45, alpha: 1.0)
            case .dark: return UIColor(red: 0.45, green: 0.3, blue: 0.2, alpha: 1.0)
            case .pale: return UIColor(red: 0.95, green: 0.9, blue: 0.88, alpha: 1.0)
            case .bronze: return UIColor(red: 0.75, green: 0.55, blue: 0.35, alpha: 1.0)
            }
        }
    }

    enum HairColor: String, Codable, CaseIterable, Identifiable {
        case black = "黑发"
        case brown = "棕发"
        case blonde = "金发"
        case red = "红发"
        case white = "白发"
        case blue = "蓝发"

        var id: String { rawValue }

        var uiColor: UIColor {
            switch self {
            case .black: return .black
            case .brown: return UIColor(red: 0.4, green: 0.25, blue: 0.1, alpha: 1.0)
            case .blonde: return UIColor(red: 0.95, green: 0.85, blue: 0.3, alpha: 1.0)
            case .red: return UIColor(red: 0.8, green: 0.2, blue: 0.15, alpha: 1.0)
            case .white: return UIColor(red: 0.92, green: 0.92, blue: 0.92, alpha: 1.0)
            case .blue: return UIColor(red: 0.2, green: 0.4, blue: 0.85, alpha: 1.0)
            }
        }
    }

    enum EyeColor: String, Codable, CaseIterable, Identifiable {
        case black = "黑瞳"
        case brown = "棕瞳"
        case blue = "蓝瞳"
        case green = "绿瞳"
        case red = "红瞳"

        var id: String { rawValue }

        var uiColor: UIColor {
            switch self {
            case .black: return .black
            case .brown: return UIColor(red: 0.4, green: 0.25, blue: 0.1, alpha: 1.0)
            case .blue: return .systemBlue
            case .green: return .systemGreen
            case .red: return .systemRed
            }
        }
    }

    enum Expression: String, Codable, CaseIterable, Identifiable {
        case neutral = "平静"
        case smile = "微笑"
        case serious = "严肃"
        case angry = "愤怒"
        case determined = "坚定"

        var id: String { rawValue }
    }

    enum MuscleLevel: String, Codable, CaseIterable, Identifiable {
        case slim = "纤细"
        case normal = "标准"
        case muscular = "健硕"
        case bulky = "魁梧"

        var id: String { rawValue }

        /// 身体宽度倍率
        var bodyWidthMultiplier: CGFloat {
            switch self {
            case .slim: return 0.85
            case .normal: return 1.0
            case .muscular: return 1.25
            case .bulky: return 1.5
            }
        }

        /// 手臂/腿部粗细倍率
        var limbThicknessMultiplier: CGFloat {
            switch self {
            case .slim: return 0.8
            case .normal: return 1.0
            case .muscular: return 1.3
            case .bulky: return 1.6
            }
        }
    }
}
