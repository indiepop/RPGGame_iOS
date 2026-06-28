import SwiftUI

enum Element: String, CaseIterable, Codable, Identifiable {
    case metal = "金"
    case wood = "木"
    case water = "水"
    case fire = "火"
    case earth = "土"

    var id: String { rawValue }

    var displayColor: Color {
        switch self {
        case .metal: return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .wood: return .green
        case .water: return .blue
        case .fire: return .red
        case .earth: return .brown
        }
    }

    /// 是否克制目标五行
    func counters(_ other: Element) -> Bool {
        switch (self, other) {
        case (.metal, .wood),
             (.wood, .earth),
             (.earth, .water),
             (.water, .fire),
             (.fire, .metal):
            return true
        default:
            return false
        }
    }

    /// 是否被目标五行克制
    func isCountered(by other: Element) -> Bool {
        other.counters(self)
    }

    /// 伤害倍率：克制 1.3，被克 0.7，无关 1.0
    static func damageMultiplier(attacker: Element, defender: Element) -> Double {
        if attacker.counters(defender) { return 1.3 }
        if attacker.isCountered(by: defender) { return 0.7 }
        return 1.0
    }
}
