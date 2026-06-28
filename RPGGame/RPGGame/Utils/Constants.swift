import CoreGraphics

enum GameConstants {
    static let mapSize: CGFloat = 2000
    static let playerSize: CGFloat = 60
    static let monsterSize: CGFloat = 36
    static let playerAttackRange: CGFloat = 70
    static let monsterDetectionRadius: CGFloat = 250
    static let monsterAttackRadius: CGFloat = 50
    static let monsterPatrolRadius: CGFloat = 150
    static let baseExpToLevel: Int = 100
    static let maxComboTime: Double = 1.5
    static let comboDamageBonus: Double = 0.5
}
