import XCTest
@testable import RPGGame

final class CombatTests: XCTestCase {
    func testDamageCalculation() {
        let result = CombatSystem.calculateDamage(
            attackerAttack: 100,
            attackerElement: .metal,
            attackerCritRate: 0,
            attackerCritDamage: 1.5,
            attackerLifeSteal: 0,
            defenderDefense: 20,
            defenderElement: .wood,
            defenderDodgeRate: 0,
            defenderBlockRate: 0,
            defenderReflect: 0,
            attackerLevel: 1,
            defenderLevel: 1
        )
        XCTAssertGreaterThan(result.damage, 0, "伤害应大于0")
    }

    func testCounterDamage() {
        let counter = CombatSystem.calculateDamage(
            attackerAttack: 100,
            attackerElement: .metal,
            attackerCritRate: 0,
            attackerCritDamage: 1.5,
            attackerLifeSteal: 0,
            defenderDefense: 0,
            defenderElement: .wood,
            defenderDodgeRate: 0,
            defenderBlockRate: 0,
            defenderReflect: 0,
            attackerLevel: 1,
            defenderLevel: 1
        )
        let normal = CombatSystem.calculateDamage(
            attackerAttack: 100,
            attackerElement: .metal,
            attackerCritRate: 0,
            attackerCritDamage: 1.5,
            attackerLifeSteal: 0,
            defenderDefense: 0,
            defenderElement: .metal,
            defenderDodgeRate: 0,
            defenderBlockRate: 0,
            defenderReflect: 0,
            attackerLevel: 1,
            defenderLevel: 1
        )
        XCTAssertGreaterThan(counter.damage, normal.damage, "克制伤害应高于无克制")
    }

    func testDodgeAvoidsDamage() {
        let result = CombatSystem.calculateDamage(
            attackerAttack: 100,
            attackerElement: .metal,
            attackerCritRate: 0,
            attackerCritDamage: 1.5,
            attackerLifeSteal: 0,
            defenderDefense: 0,
            defenderElement: .wood,
            defenderDodgeRate: 1.0,
            defenderBlockRate: 0,
            defenderReflect: 0,
            attackerLevel: 1,
            defenderLevel: 1
        )
        XCTAssertTrue(result.isDodged, "100%闪避应触发闪避")
        XCTAssertEqual(result.damage, 0, "闪避后伤害应为0")
    }

    func testRewardMultiplierForHigherLevelMonster() {
        let multiplier = CombatSystem.rewardMultiplier(playerLevel: 1, monsterLevel: 5)
        XCTAssertGreaterThan(multiplier, 1.0, "越级击杀应有奖励加成")
    }
}
