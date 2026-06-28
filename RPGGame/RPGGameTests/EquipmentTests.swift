import XCTest
@testable import RPGGame

final class EquipmentTests: XCTestCase {
    func testEquipmentNameFormat() {
        let equipment = EquipmentGenerator.generate(
            slot: .weapon,
            rarity: .common,
            element: .fire,
            level: 1,
            adjectives: []
        )
        XCTAssertTrue(equipment.displayName.contains("火"), "装备名应包含五行")
        XCTAssertTrue(equipment.displayName.contains("长剑"), "装备名应包含基础名称")
    }

    func testRarityMultiplier() {
        let common = Equipment(slot: .weapon, rarity: .common, element: .metal, level: 1, adjectives: [])
        let legendary = Equipment(slot: .weapon, rarity: .legendary, element: .metal, level: 1, adjectives: [])
        XCTAssertGreaterThan(
            legendary.finalStats[.attack, default: 0],
            common.finalStats[.attack, default: 0],
            "传说装备攻击应高于普通装备"
        )
    }

    func testAdjectiveConflict() {
        let heavy = Adjective.combatAdjectives.first { $0.id == "heavy" }!
        let light = Adjective.combatAdjectives.first { $0.id == "light" }!
        XCTAssertTrue(heavy.conflicts(with: light), "沉重与轻盈应冲突")
    }

    func testElementCounter() {
        XCTAssertTrue(Element.metal.counters(.wood), "金克木")
        XCTAssertTrue(Element.fire.isCountered(by: .water), "水克火")
        XCTAssertEqual(Element.damageMultiplier(attacker: .metal, defender: .wood), 1.3, accuracy: 0.001)
        XCTAssertEqual(Element.damageMultiplier(attacker: .metal, defender: .fire), 0.7, accuracy: 0.001)
    }

    func testEquipmentSetBonus() {
        var equipped: [EquipmentSlot: Equipment] = [:]
        let slots: [EquipmentSlot] = [.weapon, .armor]
        for slot in slots {
            let item = EquipmentGenerator.generate(slot: slot, rarity: .common, element: .fire, level: 1, adjectives: [])
            equipped[item.slot] = item
        }
        let bonuses = EquipmentSystem.elementSetBonus(equipped: equipped)
        XCTAssertEqual(bonuses[.fire], 0.1, "2件同五行应提供10%加成")
    }
}
