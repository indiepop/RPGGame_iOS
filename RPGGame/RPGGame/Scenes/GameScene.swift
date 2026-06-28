import SpriteKit
import SwiftUI
import UIKit

class GameScene: SKScene {
    weak var gameState: GameState?

    private var playerNode: PlayerNode!
    private var cameraNode: SKCameraNode!
    private var monsterNodes: [UUID: MonsterNode] = [:]
    private var mapData: MapData?
    private var lastUpdateTime: TimeInterval = 0
    private var playerMovement: CGVector = .zero
    private var lastPlayerAttackTime: TimeInterval = 0
    private let playerAttackCooldown: TimeInterval = 0.5
    private let comboTracker = ComboTracker()
    private var attackButtonNode: SKShapeNode?
    private var lastEquipped: [EquipmentSlot: Equipment]?
    private var lastAppearance: CharacterAppearance?

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.15, green: 0.48, blue: 0.16, alpha: 1.0)
        setupGrassBackground()
        mapData = MapGenerator.generateMap(in: self)
        gameState?.mapObstacles = mapData?.obstacles ?? []
        gameState?.mapRivers = mapData?.rivers ?? []
        gameState?.mapSize = self.size
        setupCamera()
        setupPlayer()
        spawnInitialMonsters()
    }

    /// 生成草地纹理：深浅不一的草地斑块与随机小草，避免纯色背景单调
    private func setupGrassBackground() {
        let textureNode = SKNode()
        textureNode.zPosition = -10
        textureNode.name = "grassBackground"

        // 1. 大面积浅绿/深绿斑块
        let patchCount = 60
        for _ in 0..<patchCount {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let radius = CGFloat.random(in: 40...120)
            let isDark = Bool.random()
            let alpha = CGFloat.random(in: 0.08...0.18)
            let color = isDark
                ? SKColor(red: 0.08, green: 0.35, blue: 0.10, alpha: alpha)
                : SKColor(red: 0.25, green: 0.62, blue: 0.22, alpha: alpha)

            let patch = SKShapeNode(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
            patch.fillColor = color
            patch.strokeColor = .clear
            patch.position = CGPoint(x: x, y: y)
            textureNode.addChild(patch)
        }

        // 2. 随机小草（短弧线）
        let grassCount = 400
        for _ in 0..<grassCount {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let length = CGFloat.random(in: 6...14)
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let endX = x + cos(angle) * length
            let endY = y + sin(angle) * length

            let path = CGMutablePath()
            path.move(to: CGPoint(x: x, y: y))
            path.addQuadCurve(
                to: CGPoint(x: endX, y: endY),
                control: CGPoint(x: (x + endX) / 2 + CGFloat.random(in: -3...3),
                                 y: (y + endY) / 2 + CGFloat.random(in: -3...3))
            )

            let blade = SKShapeNode(path: path)
            blade.strokeColor = SKColor(red: 0.18, green: 0.55, blue: 0.16, alpha: CGFloat.random(in: 0.4...0.8))
            blade.lineWidth = CGFloat.random(in: 1...2)
            blade.lineCap = .round
            textureNode.addChild(blade)
        }

        // 3. 远景微光（极淡的黄色光斑）
        let glowCount = 20
        for _ in 0..<glowCount {
            let x = CGFloat.random(in: 0...size.width)
            let y = CGFloat.random(in: 0...size.height)
            let radius = CGFloat.random(in: 60...150)
            let glow = SKShapeNode(ellipseIn: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
            glow.fillColor = SKColor(red: 0.5, green: 0.7, blue: 0.2, alpha: 0.04)
            glow.strokeColor = .clear
            glow.position = CGPoint(x: x, y: y)
            textureNode.addChild(glow)
        }

        addChild(textureNode)
    }

    private func setupCamera() {
        cameraNode = SKCameraNode()
        cameraNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        // 略微拉远镜头，让地图纹理与怪物更清晰可辨
        cameraNode.setScale(0.75)
        addChild(cameraNode)
        camera = cameraNode
    }

    private func setupPlayer() {
        guard let gameState = gameState else { return }
        playerNode = PlayerNode(size: GameConstants.playerSize, appearance: gameState.player.appearance)

        // 使用存档位置，如果没有则放在地图中心
        let startPosition: CGPoint
        if gameState.player.position == .zero {
            startPosition = CGPoint(x: size.width / 2, y: size.height / 2)
        } else {
            startPosition = gameState.player.position
        }

        playerNode.position = startPosition
        playerNode.updateAppearance(equipped: gameState.player.equipped, appearance: gameState.player.appearance)
        gameState.player.position = playerNode.position
        addChild(playerNode)
    }

    private func spawnInitialMonsters() {
        guard let gameState = gameState else { return }
        for _ in 0..<10 {
            spawnMonster(in: gameState)
        }
        // 确保玩家附近一定有怪，避免开局找不到目标
        for _ in 0..<3 {
            spawnMonsterNearPlayer(in: gameState)
        }
    }

    private func spawnMonsterNearPlayer(in gameState: GameState) {
        let level = max(1, gameState.currentMapLevel + Int.random(in: -2...3))
        let element = Element.allCases.randomElement()!
        let aiType: Monster.AIType = Bool.random() ? .aggressive : .passive
        let angle = CGFloat.random(in: 0...(2 * .pi))
        let distance = CGFloat.random(in: 150...350)
        let x = max(50, min(size.width - 50, playerNode.position.x + cos(angle) * distance))
        let y = max(50, min(size.height - 50, playerNode.position.y + sin(angle) * distance))
        let monster = Monster.create(
            level: level,
            element: element,
            aiType: aiType,
            position: CGPoint(x: x, y: y)
        )
        gameState.monsters.append(monster)
        createMonsterNode(for: monster)
    }

    private func spawnMonster(in gameState: GameState) {
        let level = max(1, gameState.currentMapLevel + Int.random(in: -2...3))
        let element = Element.allCases.randomElement()!
        let aiType: Monster.AIType = Bool.random() ? .aggressive : .passive
        let padding: CGFloat = 100
        let x = CGFloat.random(in: padding...(size.width - padding))
        let y = CGFloat.random(in: padding...(size.height - padding))
        let monster = Monster.create(
            level: level,
            element: element,
            aiType: aiType,
            position: CGPoint(x: x, y: y)
        )
        gameState.monsters.append(monster)
        createMonsterNode(for: monster)
    }

    private func createMonsterNode(for monster: Monster) {
        let node = MonsterNode(monster: monster, size: GameConstants.monsterSize)
        node.position = monster.position
        node.name = monster.id.uuidString
        addChild(node)
        monsterNodes[monster.id] = node
    }

    override func update(_ currentTime: TimeInterval) {
        guard !isPaused, let gameState = gameState else { return }

        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime
        gameState.gameTime = currentTime

        updatePlayer(deltaTime: deltaTime)
        updateMonsters(deltaTime: deltaTime)
        updatePlayerAppearance()
        playerNode.setWalking(playerMovement != .zero)
        handleCombat(currentTime: currentTime)
        cleanupDeadMonsters()
        respawnMonstersIfNeeded()
    }

    private func updatePlayer(deltaTime: TimeInterval) {
        guard let gameState = gameState else { return }
        let stats = gameState.player.totalStats
        var speed = CGFloat(stats[.speed, default: 100])

        // 河流减速
        if isPlayerInRiver() {
            speed *= 0.5
        }

        let dx = playerMovement.dx * speed * CGFloat(deltaTime)
        let dy = playerMovement.dy * speed * CGFloat(deltaTime)

        let halfSize = GameConstants.playerSize / 2
        let proposedX = max(halfSize, min(size.width - halfSize, playerNode.position.x + dx))
        let proposedY = max(halfSize, min(size.height - halfSize, playerNode.position.y + dy))

        // 分别检测 x/y 方向碰撞，实现贴边滑动
        let playerRectX = CGRect(
            x: proposedX - halfSize,
            y: playerNode.position.y - halfSize,
            width: GameConstants.playerSize,
            height: GameConstants.playerSize
        )
        let playerRectY = CGRect(
            x: playerNode.position.x - halfSize,
            y: proposedY - halfSize,
            width: GameConstants.playerSize,
            height: GameConstants.playerSize
        )

        let finalX = obstacleRects().contains { $0.intersects(playerRectX) } ? playerNode.position.x : proposedX
        let finalY = obstacleRects().contains { $0.intersects(playerRectY) } ? playerNode.position.y : proposedY

        playerNode.position = CGPoint(x: finalX, y: finalY)
        gameState.player.position = playerNode.position

        updateCameraPosition()
    }

    private func obstacleRects() -> [CGRect] {
        mapData?.obstacles ?? []
    }

    private func isPlayerInRiver() -> Bool {
        guard let rivers = mapData?.rivers else { return false }
        let halfSize = GameConstants.playerSize / 2
        let playerRect = CGRect(
            x: playerNode.position.x - halfSize,
            y: playerNode.position.y - halfSize,
            width: GameConstants.playerSize,
            height: GameConstants.playerSize
        )
        return rivers.contains { $0.intersects(playerRect) }
    }

    private func updateCameraPosition() {
        // cameraNode 被拉远（scale < 1），相机实际看到的场景范围要除以 scale
        let scale = max(cameraNode.xScale, cameraNode.yScale)
        let viewportSize = self.view?.bounds.size ?? CGSize(width: size.width, height: size.height)
        let halfViewportWidth = (viewportSize.width / 2) / scale
        let halfViewportHeight = (viewportSize.height / 2) / scale

        let minX = halfViewportWidth
        let maxX = size.width - halfViewportWidth
        let minY = halfViewportHeight
        let maxY = size.height - halfViewportHeight

        let cameraX = max(minX, min(maxX, playerNode.position.x))
        let cameraY = max(minY, min(maxY, playerNode.position.y))
        cameraNode.position = CGPoint(x: cameraX, y: cameraY)
    }

    private func updateMonsters(deltaTime: TimeInterval) {
        guard let gameState = gameState else { return }
        for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
            MonsterAI.update(
                monster: &gameState.monsters[index],
                playerPosition: playerNode.position,
                deltaTime: deltaTime
            )
            if let node = monsterNodes[gameState.monsters[index].id] {
                node.position = gameState.monsters[index].position
                node.update(hp: gameState.monsters[index].hp)
            }
        }
    }

    private func updatePlayerAppearance() {
        guard let gameState = gameState else { return }
        let equipped = gameState.player.equipped
        let appearance = gameState.player.appearance
        if equipped == lastEquipped && appearance == lastAppearance { return }
        lastEquipped = equipped
        lastAppearance = appearance
        playerNode.updateAppearance(equipped: equipped, appearance: appearance)
    }

    private func handleCombat(currentTime: TimeInterval) {
        guard let gameState = gameState else { return }

        // 怪物攻击玩家
        for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
            let monster = gameState.monsters[index]
            let distance = hypot(monster.position.x - playerNode.position.x,
                                 monster.position.y - playerNode.position.y)
            if distance < GameConstants.monsterAttackRadius {
                if currentTime - monster.lastAttackTime > monster.attackCooldown {
                    let result = CombatSystem.monsterAttack(monster: monster, player: gameState.player)
                    applyDamageToPlayer(result: result)
                    gameState.monsters[index].lastAttackTime = currentTime
                }
            }
        }
    }

    /// 玩家手动发起攻击（由 UI 层的攻击按钮调用）
    func performAttack() {
        guard let gameState = gameState else { return }
        let currentTime = gameState.gameTime
        guard currentTime - lastPlayerAttackTime >= playerAttackCooldown else { return }

        let combo = comboTracker.registerAttack(currentTime: currentTime)
        lastPlayerAttackTime = currentTime

        // 播放攻击动作
        playerNode.playAttackAnimation()

        // 计算攻击方向：优先朝向最近怪物，否则默认向上
        var attackDirection = CGVector(dx: 0, dy: 1)
        var targetIndex: Int?

        if let nearestIndex = findNearestMonsterInRange(range: GameConstants.playerAttackRange) {
            targetIndex = nearestIndex
            let monster = gameState.monsters[nearestIndex]
            let dx = monster.position.x - playerNode.position.x
            let dy = monster.position.y - playerNode.position.y
            let distance = hypot(dx, dy)
            if distance > 0 {
                attackDirection = CGVector(dx: dx / distance, dy: dy / distance)
            }
        }

        // 播放攻击特效
        showSlashEffect(direction: attackDirection, combo: combo)

        // 对目标造成伤害
        if let index = targetIndex {
            let result = CombatSystem.playerAttack(
                player: gameState.player,
                monster: gameState.monsters[index],
                comboMultiplier: combo.damageMultiplier
            )
            applyDamageToMonster(at: index, result: result, combo: combo, direction: attackDirection)
        } else {
            gameState.addMessage(combo.displayName, type: .normal)
        }
    }

    /// 玩家释放技能（由 UI 层调用）
    func performSkill(_ skill: Skill) {
        guard let gameState = gameState else { return }
        let currentTime = gameState.gameTime
        guard gameState.skillCooldowns[skill.id]?.isReady(currentTime: currentTime, cooldown: skill.cooldown) == true else { return }

        gameState.skillCooldowns[skill.id]?.markUsed(currentTime: currentTime)

        // 播放技能动作
        playerNode.playSkillAnimation(skill)

        switch skill.effect {
        case .heavyStrike:
            performHeavyStrike(skill: skill)
        case .whirlwind:
            performWhirlwind(skill: skill)
        case .charge:
            performCharge(skill: skill)
        case .elementalBurst:
            performElementalBurst(skill: skill)
        }
    }

    private func performHeavyStrike(skill: Skill) {
        guard let gameState = gameState else { return }
        if let index = findNearestMonsterInRange(range: GameConstants.playerAttackRange) {
            let monster = gameState.monsters[index]
            let dx = monster.position.x - playerNode.position.x
            let dy = monster.position.y - playerNode.position.y
            let distance = hypot(dx, dy)
            let direction = distance > 0 ? CGVector(dx: dx / distance, dy: dy / distance) : CGVector(dx: 0, dy: 1)

            let result = CombatSystem.playerAttack(
                player: gameState.player,
                monster: monster,
                comboMultiplier: skill.damageMultiplier
            )
            applyDamageToMonster(
                at: index,
                result: result,
                combo: .skill(knockback: 40),
                direction: direction
            )
            gameState.addMessage("\(skill.name)!", type: .damage)
            showSlashEffect(direction: direction, combo: .tripleSlash)
        }
    }

    private func performWhirlwind(skill: Skill) {
        guard let gameState = gameState else { return }
        showWhirlwindEffect()
        let range: CGFloat = GameConstants.playerAttackRange * 1.5
        for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
            let monster = gameState.monsters[index]
            let distance = hypot(monster.position.x - playerNode.position.x,
                                 monster.position.y - playerNode.position.y)
            guard distance < range else { continue }

            let dx = monster.position.x - playerNode.position.x
            let dy = monster.position.y - playerNode.position.y
            let dirDistance = hypot(dx, dy)
            let direction = dirDistance > 0 ? CGVector(dx: dx / dirDistance, dy: dy / dirDistance) : CGVector(dx: 0, dy: 1)

            let result = CombatSystem.playerAttack(
                player: gameState.player,
                monster: monster,
                comboMultiplier: skill.damageMultiplier
            )
            applyDamageToMonster(
                at: index,
                result: result,
                combo: .skill(knockback: 20),
                direction: direction
            )
        }
        gameState.addMessage("\(skill.name)!", type: .damage)
    }

    private func performCharge(skill: Skill) {
        guard let gameState = gameState else { return }
        let dashDistance: CGFloat = 150
        var direction = CGVector(dx: 0, dy: 1)
        if let index = findNearestMonsterInRange(range: GameConstants.playerAttackRange * 2) {
            let monster = gameState.monsters[index]
            let dx = monster.position.x - playerNode.position.x
            let dy = monster.position.y - playerNode.position.y
            let distance = hypot(dx, dy)
            if distance > 0 {
                direction = CGVector(dx: dx / distance, dy: dy / distance)
            }
        }

        showChargeEffect(direction: direction, distance: dashDistance)

        let newX = max(GameConstants.playerSize / 2, min(size.width - GameConstants.playerSize / 2,
                                                         playerNode.position.x + direction.dx * dashDistance))
        let newY = max(GameConstants.playerSize / 2, min(size.height - GameConstants.playerSize / 2,
                                                         playerNode.position.y + direction.dy * dashDistance))
        let dash = SKAction.move(to: CGPoint(x: newX, y: newY), duration: 0.15)
        playerNode.run(dash)
        gameState.player.position = CGPoint(x: newX, y: newY)

        for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
            let monster = gameState.monsters[index]
            let distance = hypot(monster.position.x - newX, monster.position.y - newY)
            if distance < GameConstants.playerAttackRange {
                let result = CombatSystem.playerAttack(
                    player: gameState.player,
                    monster: monster,
                    comboMultiplier: skill.damageMultiplier
                )
                applyDamageToMonster(
                    at: index,
                    result: result,
                    combo: .skill(knockback: 30),
                    direction: direction
                )
            }
        }
        gameState.addMessage("\(skill.name)!", type: .damage)
    }

    private func performElementalBurst(skill: Skill) {
        guard let gameState = gameState else { return }
        let element = gameState.player.attackElement

        switch element {
        case .metal:
            // 金属护盾：临时增加防御（简化：直接回血并加消息）
            gameState.player.hp = min(gameState.player.maxHp, gameState.player.hp + gameState.player.maxHp * 0.15)
            gameState.addMessage("盾墙！防御提升", type: .heal)
            showBuffEffect(color: .yellow)
        case .wood:
            // 治愈
            gameState.player.hp = min(gameState.player.maxHp, gameState.player.hp + gameState.player.maxHp * 0.3)
            gameState.addMessage("治愈！生命回复", type: .heal)
            showBuffEffect(color: .green)
        case .water:
            // 冰甲
            gameState.player.hp = min(gameState.player.maxHp, gameState.player.hp + gameState.player.maxHp * 0.15)
            gameState.addMessage("冰甲！获得护盾", type: .heal)
            showBuffEffect(color: .blue)
        case .fire:
            // 火焰爆发：范围高伤害
            let range: CGFloat = GameConstants.playerAttackRange * 2
            showElementalBurstEffect(color: .red)
            for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
                let monster = gameState.monsters[index]
                let distance = hypot(monster.position.x - playerNode.position.x,
                                     monster.position.y - playerNode.position.y)
                guard distance < range else { continue }
                let result = CombatSystem.playerAttack(
                    player: gameState.player,
                    monster: monster,
                    comboMultiplier: skill.damageMultiplier
                )
                applyDamageToMonster(
                    at: index,
                    result: result,
                    combo: .skill(knockback: 50),
                    direction: CGVector(dx: 0, dy: 1)
                )
            }
            gameState.addMessage("火焰爆发!", type: .damage)
        case .earth:
            // 石化：回血 + 范围伤害
            gameState.player.hp = min(gameState.player.maxHp, gameState.player.hp + gameState.player.maxHp * 0.1)
            showElementalBurstEffect(color: .brown)
            let range: CGFloat = GameConstants.playerAttackRange
            for index in gameState.monsters.indices where !gameState.monsters[index].isDead {
                let monster = gameState.monsters[index]
                let distance = hypot(monster.position.x - playerNode.position.x,
                                     monster.position.y - playerNode.position.y)
                guard distance < range else { continue }
                let result = CombatSystem.playerAttack(
                    player: gameState.player,
                    monster: monster,
                    comboMultiplier: skill.damageMultiplier
                )
                applyDamageToMonster(
                    at: index,
                    result: result,
                    combo: .skill(knockback: 30),
                    direction: CGVector(dx: 0, dy: 1)
                )
            }
            gameState.addMessage("石化护甲!", type: .damage)
        }
    }

    private func showBuffEffect(color: UIColor) {
        let ring = SKShapeNode(circleOfRadius: GameConstants.playerSize)
        ring.strokeColor = color
        ring.fillColor = color.withAlphaComponent(0.3)
        ring.position = playerNode.position
        ring.zPosition = 15
        addChild(ring)

        let expand = SKAction.scale(to: 2.0, duration: 0.5)
        let fade = SKAction.fadeOut(withDuration: 0.5)
        ring.run(SKAction.sequence([SKAction.group([expand, fade]), SKAction.removeFromParent()]))
    }

    private func showElementalBurstEffect(color: UIColor) {
        let burst = SKShapeNode(circleOfRadius: GameConstants.playerAttackRange * 2)
        burst.strokeColor = color
        burst.fillColor = color.withAlphaComponent(0.2)
        burst.position = playerNode.position
        burst.zPosition = 15
        addChild(burst)

        let expand = SKAction.scale(to: 1.5, duration: 0.4)
        let fade = SKAction.fadeOut(withDuration: 0.4)
        burst.run(SKAction.sequence([SKAction.group([expand, fade]), SKAction.removeFromParent()]))
    }

    private func findNearestMonsterInRange(range: CGFloat) -> Int? {
        guard let gameState = gameState else { return nil }
        var nearestIndex: Int?
        var nearestDistance: CGFloat = .greatestFiniteMagnitude
        for (index, monster) in gameState.monsters.enumerated() where !monster.isDead {
            let distance = hypot(monster.position.x - playerNode.position.x,
                                 monster.position.y - playerNode.position.y)
            if distance < range && distance < nearestDistance {
                nearestDistance = distance
                nearestIndex = index
            }
        }
        return nearestIndex
    }

    private func applyDamageToMonster(at index: Int, result: CombatResult, combo: ComboTier = .normal, direction: CGVector = .zero) {
        guard let gameState = gameState else { return }
        gameState.monsters[index].hp -= result.damage
        gameState.player.hp = min(gameState.player.maxHp, gameState.player.hp + result.lifeSteal)

        var monster = gameState.monsters[index]

        // 命中特效与受击反馈
        showHitEffect(at: monster.position, element: monster.element, isCritical: result.isCritical)
        flashMonsterNode(monster.id)

        // 击退
        if combo.knockback > 0 {
            let kb = combo.knockback
            monster.position.x += direction.dx * kb
            monster.position.y += direction.dy * kb
            gameState.monsters[index].position = monster.position
            if let node = monsterNodes[monster.id] {
                node.position = monster.position
            }
        }

        showDamageLabel(text: "\(Int(result.damage))", at: monster.position, color: result.isCritical ? .red : .white)

        if !combo.displayName.isEmpty {
            gameState.addMessage(combo.displayName, type: .damage)
        }
        if !result.message.isEmpty {
            gameState.addMessage(result.message, type: .damage)
        }

        if monster.hp <= 0 {
            gameState.monsters[index].state = .dead
            handleMonsterDeath(at: index)
        }
    }

    private func applyDamageToPlayer(result: CombatResult) {
        guard let gameState = gameState else { return }
        gameState.player.hp -= result.damage
        showDamageLabel(text: "-\(Int(result.damage))", at: playerNode.position, color: .orange)

        if result.damage > 0 {
            gameState.addMessage("受到 \(Int(result.damage)) 点伤害", type: .damage)
        }

        if gameState.player.hp <= 0 {
            gameState.addMessage("你阵亡了！", type: .death)
            // 简单复活逻辑：回满血并回到地图中心
            gameState.player.hp = gameState.player.maxHp
            playerNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
            gameState.player.position = playerNode.position
        }
    }

    private func handleMonsterDeath(at index: Int) {
        guard let gameState = gameState else { return }
        let monster = gameState.monsters[index]
        let multiplier = CombatSystem.rewardMultiplier(playerLevel: gameState.player.level, monsterLevel: monster.level)
        let exp = Int(Double(monster.baseExp) * multiplier)
        let gold = Int(Double(monster.baseGold) * multiplier)

        gameState.player.gainExp(exp)
        gameState.player.gold += gold

        // 装备掉落概率：基础 40%，Boss 必掉
        let baseDropChance = monster.aiType == .boss ? 1.0 : 0.4
        let didDrop = Double.random(in: 0...1) < baseDropChance

        if didDrop {
            let drop = EquipmentGenerator.generateDrop(monsterLevel: monster.level, monsterElement: monster.element)
            gameState.player.inventory.append(drop)
            gameState.addMessage("击杀 \(monster.name)，获得 \(exp) 经验、\(gold) 金币、掉落 [\(drop.displayName)]", type: .loot)

            if let node = monsterNodes[monster.id] {
                showLootEffects(at: monster.position, drop: drop)
                node.playDeathAnimation { [weak self] in
                    node.removeFromParent()
                    self?.monsterNodes.removeValue(forKey: monster.id)
                }
            }
        } else {
            gameState.addMessage("击杀 \(monster.name)，获得 \(exp) 经验、\(gold) 金币", type: .loot)

            if let node = monsterNodes[monster.id] {
                node.playDeathAnimation { [weak self] in
                    node.removeFromParent()
                    self?.monsterNodes.removeValue(forKey: monster.id)
                }
            }
        }
    }

    private func cleanupDeadMonsters() {
        guard let gameState = gameState else { return }
        gameState.monsters.removeAll { $0.isDead }
    }

    private func respawnMonstersIfNeeded() {
        guard let gameState = gameState else { return }
        while gameState.monsters.count < 10 {
            spawnMonster(in: gameState)
        }
    }

    private func showDamageLabel(text: String, at position: CGPoint, color: UIColor) {
        let label = SKLabelNode(text: text)
        label.fontColor = color
        label.fontSize = 16
        label.position = position
        addChild(label)

        let move = SKAction.moveBy(x: 0, y: 30, duration: 0.8)
        let fade = SKAction.fadeOut(withDuration: 0.8)
        let group = SKAction.group([move, fade])
        let remove = SKAction.removeFromParent()
        label.run(SKAction.sequence([group, remove]))
    }

    // MARK: - 战斗特效

    /// 斩击弧光特效
    private func showSlashEffect(direction: CGVector, combo: ComboTier) {
        guard let gameState = gameState else { return }
        let length: CGFloat = GameConstants.playerAttackRange
        let startAngle = atan2(direction.dy, direction.dx) - .pi / 3
        let endAngle = atan2(direction.dy, direction.dx) + .pi / 3

        let path = UIBezierPath()
        path.move(to: CGPoint(x: playerNode.position.x, y: playerNode.position.y))
        path.addArc(
            withCenter: playerNode.position,
            radius: length * 0.7,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: true
        )

        let element = gameState.player.attackElement
        let slash = SKShapeNode(path: path.cgPath)
        slash.lineWidth = combo == .tripleSlash ? 8 : combo == .doubleStrike ? 5 : 4
        slash.strokeColor = uiColor(for: element)
        slash.fillColor = .clear
        slash.position = .zero
        slash.zPosition = 10
        addChild(slash)

        let fade = SKAction.fadeOut(withDuration: 0.15)
        let remove = SKAction.removeFromParent()
        slash.run(SKAction.sequence([fade, remove]))
    }

    /// 命中爆炸/粒子特效
    private func showHitEffect(at position: CGPoint, element: Element, isCritical: Bool) {
        let color = uiColor(for: element)
        let particleCount = isCritical ? 12 : 6

        for i in 0..<particleCount {
            let particle = SKShapeNode(circleOfRadius: isCritical ? 5 : 3)
            particle.fillColor = color
            particle.strokeColor = .clear
            particle.position = position
            addChild(particle)

            let angle = Double(i) * (2 * .pi / Double(particleCount)) + Double.random(in: -0.3...0.3)
            let distance = CGFloat.random(in: 20...50) * (isCritical ? 1.5 : 1.0)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.3)
            let fade = SKAction.fadeOut(withDuration: 0.3)
            let scale = SKAction.scale(to: 0.1, duration: 0.3)
            let group = SKAction.group([move, fade, scale])
            let remove = SKAction.removeFromParent()
            particle.run(SKAction.sequence([group, remove]))
        }

        if isCritical {
            shakeScreen()
        }
    }

    /// 怪物受击闪烁
    private func flashMonsterNode(_ monsterID: UUID) {
        guard let node = monsterNodes[monsterID] else { return }
        node.flash()
    }

    /// 屏幕震动
    private func shakeScreen() {
        let shake = SKAction.sequence([
            SKAction.moveBy(x: 5, y: 0, duration: 0.03),
            SKAction.moveBy(x: -10, y: 0, duration: 0.03),
            SKAction.moveBy(x: 8, y: 5, duration: 0.03),
            SKAction.moveBy(x: -5, y: -5, duration: 0.03),
            SKAction.moveBy(x: 0, y: 3, duration: 0.03),
            SKAction.moveBy(x: 0, y: -3, duration: 0.03)
        ])
        self.run(shake)
    }

    private func uiColor(for element: Element) -> UIColor {
        switch element {
        case .metal: return .systemYellow
        case .wood: return .systemGreen
        case .water: return .systemBlue
        case .fire: return .systemRed
        case .earth: return .brown
        }
    }

    private func uiColor(for rarity: Rarity) -> UIColor {
        switch rarity {
        case .common: return .white
        case .uncommon: return .green
        case .rare: return .blue
        case .epic: return .yellow
        case .legendary: return .red
        }
    }

    /// 旋风斩特效：以玩家为中心的旋转圆环
    private func showWhirlwindEffect() {
        let ring = SKShapeNode(circleOfRadius: GameConstants.playerAttackRange * 1.2)
        ring.strokeColor = uiColor(for: gameState?.player.attackElement ?? .metal)
        ring.fillColor = .clear
        ring.lineWidth = 4
        ring.position = playerNode.position
        ring.zPosition = 10
        addChild(ring)

        let expand = SKAction.scale(to: 1.5, duration: 0.3)
        let fade = SKAction.fadeOut(withDuration: 0.3)
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.3)
        let group = SKAction.group([expand, fade, rotate])
        ring.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    /// 突刺特效：玩家拖影
    private func showChargeEffect(direction: CGVector, distance: CGFloat) {
        let trailCount = 5
        for i in 0..<trailCount {
            let offset = CGFloat(i) / CGFloat(trailCount) * distance
            let ghost = PlayerNode(size: GameConstants.playerSize)
            ghost.position = CGPoint(
                x: playerNode.position.x - direction.dx * offset,
                y: playerNode.position.y - direction.dy * offset
            )
            ghost.alpha = 0.5 - Double(i) * 0.08
            ghost.zPosition = 9
            addChild(ghost)
            ghost.run(SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.removeFromParent()
            ]))
        }
    }

    /// 掉落物综合特效：根据稀有度展示不同强度的效果
    private func showLootEffects(at position: CGPoint, drop: Equipment) {
        switch drop.rarity {
        case .common, .uncommon:
            showLootGlow(at: position, rarity: drop.rarity)
            showLootNameLabel(text: drop.displayName, at: position, rarity: drop.rarity, fontSize: 12, duration: 1.0)
        case .rare:
            showLootGlow(at: position, rarity: drop.rarity)
            showRareLootBurst(at: position, rarity: drop.rarity)
            showLootNameLabel(text: drop.displayName, at: position, rarity: drop.rarity, fontSize: 14, duration: 1.5)
        case .epic:
            showEpicLoot(at: position, drop: drop)
        case .legendary:
            showLegendaryLoot(at: position, drop: drop)
        }
    }

    /// 史诗装备掉落展示：金色大字、光环、粒子、屏幕轻震
    private func showEpicLoot(at position: CGPoint, drop: Equipment) {
        let color = uiColor(for: drop.rarity)

        // 强烈光效
        showLootGlow(at: position, rarity: drop.rarity, radius: GameConstants.monsterSize * 1.2)

        // 金色粒子爆发
        showRareLootBurst(at: position, rarity: drop.rarity)

        // 金色扩散光环
        let ring = SKShapeNode(circleOfRadius: GameConstants.monsterSize * 0.8)
        ring.strokeColor = color
        ring.fillColor = .clear
        ring.lineWidth = 4
        ring.position = position
        ring.zPosition = 14
        addChild(ring)
        let expand = SKAction.scale(to: 3.0, duration: 1.0)
        let fade = SKAction.fadeOut(withDuration: 1.0)
        ring.run(SKAction.sequence([SKAction.group([expand, fade]), SKAction.removeFromParent()]))

        // 大字飘字，持续 2 秒
        showLootNameLabel(text: drop.displayName, at: position, rarity: drop.rarity, fontSize: 18, duration: 2.0, scale: 1.2)

        // 屏幕轻震
        shakeScreen()
    }

    /// 传说装备掉落展示：红色超大字、强烈光环、大量粒子、强烈屏幕震动
    private func showLegendaryLoot(at position: CGPoint, drop: Equipment) {
        let color = uiColor(for: drop.rarity)

        // 强烈光效
        showLootGlow(at: position, rarity: drop.rarity, radius: GameConstants.monsterSize * 1.5)

        // 大量粒子爆发
        showRareLootBurst(at: position, rarity: drop.rarity)

        // 多重扩散光环
        for delay in [0.0, 0.2, 0.4] {
            let ring = SKShapeNode(circleOfRadius: GameConstants.monsterSize * 0.5)
            ring.strokeColor = color
            ring.fillColor = .clear
            ring.lineWidth = 4
            ring.position = position
            ring.zPosition = 14
            addChild(ring)
            let wait = SKAction.wait(forDuration: delay)
            let expand = SKAction.scale(to: 3.5, duration: 1.2)
            let fade = SKAction.fadeOut(withDuration: 1.2)
            ring.run(SKAction.sequence([wait, SKAction.group([expand, fade]), SKAction.removeFromParent()]))
        }

        // 超大字飘字，闪烁缩放，持续 2.5 秒
        let label = SKLabelNode(text: drop.displayName)
        label.fontColor = color
        label.fontSize = 22
        label.fontName = "HelveticaNeue-Bold"
        label.position = CGPoint(x: position.x, y: position.y + GameConstants.monsterSize * 1.2)
        label.zPosition = 25
        addChild(label)

        let move = SKAction.moveBy(x: 0, y: 50, duration: 2.5)
        let fade = SKAction.fadeOut(withDuration: 2.5)
        let scaleUp = SKAction.scale(to: 1.5, duration: 0.3)
        let scaleDown = SKAction.scale(to: 1.2, duration: 0.3)
        let pulse = SKAction.repeat(SKAction.sequence([scaleUp, scaleDown]), count: 4)
        let group = SKAction.group([move, fade, pulse])
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))

        // 强烈屏幕震动
        let strongShake = SKAction.sequence([
            SKAction.moveBy(x: 8, y: 0, duration: 0.04),
            SKAction.moveBy(x: -16, y: 0, duration: 0.04),
            SKAction.moveBy(x: 12, y: 8, duration: 0.04),
            SKAction.moveBy(x: -8, y: -8, duration: 0.04),
            SKAction.moveBy(x: 0, y: 6, duration: 0.04),
            SKAction.moveBy(x: 0, y: -6, duration: 0.04),
            SKAction.moveBy(x: 4, y: 4, duration: 0.04),
            SKAction.moveBy(x: -4, y: -4, duration: 0.04)
        ])
        self.run(strongShake)
    }

    /// 掉落物名称飘字
    private func showLootNameLabel(text: String, at position: CGPoint, rarity: Rarity, fontSize: CGFloat, duration: TimeInterval, scale: CGFloat = 1.0) {
        let label = SKLabelNode(text: text)
        label.fontColor = uiColor(for: rarity)
        label.fontSize = fontSize
        label.fontName = "HelveticaNeue-Bold"
        label.position = CGPoint(x: position.x, y: position.y + GameConstants.monsterSize)
        label.zPosition = 20
        addChild(label)

        let move = SKAction.moveBy(x: 0, y: 40, duration: duration)
        let fade = SKAction.fadeOut(withDuration: duration)
        var actions: [SKAction] = [move, fade]
        if scale != 1.0 {
            actions.append(SKAction.scale(to: scale, duration: duration * 0.5))
        }
        let group = SKAction.group(actions)
        label.run(SKAction.sequence([group, SKAction.removeFromParent()]))
    }

    /// 高品质装备额外粒子爆发
    private func showRareLootBurst(at position: CGPoint, rarity: Rarity) {
        let color = uiColor(for: rarity)
        let count = rarity == .legendary ? 36 : rarity == .epic ? 24 : 10

        for i in 0..<count {
            let particle = SKShapeNode(circleOfRadius: rarity == .legendary ? 6 : rarity == .epic ? 4 : 3)
            particle.fillColor = color
            particle.strokeColor = .clear
            particle.position = position
            particle.zPosition = 15
            addChild(particle)

            let angle = Double(i) * (2 * .pi / Double(count))
            let distance = CGFloat.random(in: 40...100) * (rarity == .legendary ? 1.8 : rarity == .epic ? 1.4 : 1.0)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.8)
            let fade = SKAction.fadeOut(withDuration: 0.8)
            let scale = SKAction.scale(to: 0.1, duration: 0.8)
            let group = SKAction.group([move, fade, scale])
            particle.run(SKAction.sequence([group, SKAction.removeFromParent()]))
        }
    }

    /// 掉落物光效
    private func showLootGlow(at position: CGPoint, rarity: Rarity, radius: CGFloat? = nil) {
        let color = uiColor(for: rarity)
        let finalRadius = radius ?? GameConstants.monsterSize * 0.6
        let glow = SKShapeNode(circleOfRadius: finalRadius)
        glow.fillColor = color.withAlphaComponent(0.4)
        glow.strokeColor = color
        glow.lineWidth = rarity == .legendary ? 4 : rarity == .epic ? 3 : 2
        glow.position = position
        glow.zPosition = 5
        addChild(glow)

        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.4, duration: 0.3),
            SKAction.scale(to: 1.0, duration: 0.3)
        ])
        let duration = rarity == .legendary ? 2.0 : rarity == .epic ? 1.5 : 0.8
        let fade = SKAction.fadeOut(withDuration: duration)
        glow.run(SKAction.sequence([SKAction.repeat(pulse, count: 3), fade, SKAction.removeFromParent()]))
    }

    /// 由 UI 层调用，设置玩家移动方向（已归一化）
    func setPlayerMovement(dx: CGFloat, dy: CGFloat) {
        playerMovement = CGVector(dx: dx, dy: dy)
    }
}
