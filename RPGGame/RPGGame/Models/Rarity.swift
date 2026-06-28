import SwiftUI

enum Rarity: String, CaseIterable, Codable, Identifiable, Comparable {
    case common = "普通"
    case uncommon = "优秀"
    case rare = "稀有"
    case epic = "史诗"
    case legendary = "传说"

    var id: String { rawValue }

    var displayColor: Color {
        switch self {
        case .common: return .white
        case .uncommon: return .green
        case .rare: return .blue
        case .epic: return .yellow
        case .legendary: return .red
        }
    }

    /// 在白色/浅色背景上可读的文本颜色
    var textColor: Color {
        switch self {
        case .common: return .gray
        case .uncommon: return .green
        case .rare: return .blue
        case .epic: return Color(red: 0.8, green: 0.5, blue: 0.0) // 深金色
        case .legendary: return .red
        }
    }

    var statMultiplier: Double {
        switch self {
        case .common: return 1.0
        case .uncommon: return 1.2
        case .rare: return 1.5
        case .epic: return 2.0
        case .legendary: return 3.0
        }
    }

    var dropWeight: Int {
        switch self {
        case .common: return 60
        case .uncommon: return 25
        case .rare: return 10
        case .epic: return 4
        case .legendary: return 1
        }
    }

    var minAdjectives: Int {
        switch self {
        case .common: return 0
        case .uncommon: return 1
        case .rare: return 1
        case .epic: return 2
        case .legendary: return 3
        }
    }

    var maxAdjectives: Int {
        switch self {
        case .common: return 1
        case .uncommon: return 1
        case .rare: return 2
        case .epic: return 3
        case .legendary: return 3
        }
    }

    static func < (lhs: Rarity, rhs: Rarity) -> Bool {
        lhs.statMultiplier < rhs.statMultiplier
    }

    /// 随机按掉落权重选择一个稀有度
    static func random() -> Rarity {
        let total = allCases.reduce(0) { $0 + $1.dropWeight }
        var roll = Int.random(in: 0..<total)
        for rarity in allCases {
            roll -= rarity.dropWeight
            if roll < 0 { return rarity }
        }
        return .common
    }
}
