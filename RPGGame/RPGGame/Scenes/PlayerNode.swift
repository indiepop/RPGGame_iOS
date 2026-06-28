import SpriteKit

/// 玩家角色节点：绘制带有五官、表情、肤色、肌肉的人形，根据装备改变外观，并支持走/攻/技能动作
class PlayerNode: SKNode {
    private let bodySize: CGFloat
    private var appearance: CharacterAppearance

    // 身体部位直接引用
    private var bodyLayer: SKNode!
    private var leftLeg: SKShapeNode!
    private var rightLeg: SKShapeNode!
    private var body: SKShapeNode!
    private var leftArm: SKShapeNode!
    private var rightArm: SKShapeNode!
    private var head: SKShapeNode!

    // 装备层直接引用
    private var equipmentLayer: SKNode!

    // 动画状态
    private var isWalking = false
    private let walkActionKey = "walkAnimation"
    private let attackActionKey = "attackAnimation"
    private let skillActionKey = "skillAnimation"

    init(size: CGFloat, appearance: CharacterAppearance) {
        self.bodySize = size
        self.appearance = appearance
        super.init()
        self.zPosition = 5
        buildBody()
    }

    convenience init(size: CGFloat) {
        self.init(size: size, appearance: CharacterTemplate.warrior.defaultAppearance)
    }

    required init?(coder aDecoder: NSCoder) {
        self.bodySize = GameConstants.playerSize
        self.appearance = CharacterTemplate.warrior.defaultAppearance
        super.init(coder: aDecoder)
        self.zPosition = 5
        buildBody()
    }

    // MARK: - 身体构建

    private func buildBody() {
        // 清理旧节点
        bodyLayer?.removeFromParent()
        equipmentLayer?.removeFromParent()

        let s = bodySize
        let layer = SKNode()
        layer.name = "bodyLayer"
        layer.zPosition = 1
        addChild(layer)
        self.bodyLayer = layer

        let skinColor = appearance.skinColor.uiColor
        let hairColor = appearance.hairColor.uiColor
        let muscle = appearance.muscleLevel

        // 腿部
        let legWidth = s * 0.12 * muscle.limbThicknessMultiplier
        let leftLeg = SKShapeNode(rectOf: CGSize(width: legWidth, height: s * 0.45), cornerRadius: 4)
        leftLeg.fillColor = .darkGray
        leftLeg.strokeColor = .clear
        leftLeg.position = CGPoint(x: -s * 0.09, y: -s * 0.35)
        layer.addChild(leftLeg)
        self.leftLeg = leftLeg

        let rightLeg = SKShapeNode(rectOf: CGSize(width: legWidth, height: s * 0.45), cornerRadius: 4)
        rightLeg.fillColor = .darkGray
        rightLeg.strokeColor = .clear
        rightLeg.position = CGPoint(x: s * 0.09, y: -s * 0.35)
        layer.addChild(rightLeg)
        self.rightLeg = rightLeg

        // 身体
        let bodyWidth = s * 0.35 * muscle.bodyWidthMultiplier
        let body = SKShapeNode(rectOf: CGSize(width: bodyWidth, height: s * 0.45), cornerRadius: 6)
        body.fillColor = .systemBlue
        body.strokeColor = .clear
        body.position = CGPoint(x: 0, y: s * 0.15)
        layer.addChild(body)
        self.body = body

        // 胸肌/腹肌线条
        if muscle == .muscular || muscle == .bulky {
            let lineColor = skinColor.withAlphaComponent(0.4)
            let chestLine = SKShapeNode(rectOf: CGSize(width: bodyWidth * 0.6, height: 2))
            chestLine.fillColor = lineColor
            chestLine.position = CGPoint(x: 0, y: s * 0.25)
            layer.addChild(chestLine)

            let absLine1 = SKShapeNode(rectOf: CGSize(width: bodyWidth * 0.4, height: 2))
            absLine1.fillColor = lineColor
            absLine1.position = CGPoint(x: 0, y: s * 0.15)
            layer.addChild(absLine1)

            let absLine2 = SKShapeNode(rectOf: CGSize(width: bodyWidth * 0.4, height: 2))
            absLine2.fillColor = lineColor
            absLine2.position = CGPoint(x: 0, y: s * 0.05)
            layer.addChild(absLine2)
        }

        // 手臂
        let armWidth = s * 0.1 * muscle.limbThicknessMultiplier
        let leftArm = SKShapeNode(rectOf: CGSize(width: armWidth, height: s * 0.4), cornerRadius: 4)
        leftArm.fillColor = skinColor
        leftArm.strokeColor = .clear
        leftArm.position = CGPoint(x: -s * 0.28 - (muscle.bodyWidthMultiplier - 1) * s * 0.05, y: s * 0.15)
        layer.addChild(leftArm)
        self.leftArm = leftArm

        let rightArm = SKShapeNode(rectOf: CGSize(width: armWidth, height: s * 0.4), cornerRadius: 4)
        rightArm.fillColor = skinColor
        rightArm.strokeColor = .clear
        rightArm.position = CGPoint(x: s * 0.28 + (muscle.bodyWidthMultiplier - 1) * s * 0.05, y: s * 0.15)
        layer.addChild(rightArm)
        self.rightArm = rightArm

        // 头部
        let head = SKShapeNode(circleOfRadius: s * 0.18)
        head.fillColor = skinColor
        head.strokeColor = .clear
        head.position = CGPoint(x: 0, y: s * 0.55)
        layer.addChild(head)
        self.head = head

        // 头发（简化：头顶小圆，避免 SKCropNode 在某些设备/模拟器上渲染异常）
        let hair = SKShapeNode(circleOfRadius: s * 0.18)
        hair.fillColor = hairColor
        hair.strokeColor = .clear
        hair.position = CGPoint(x: 0, y: s * 0.62)
        layer.addChild(hair)

        // 眉毛
        addEyebrow(at: CGPoint(x: -s * 0.07, y: s * 0.6), width: s * 0.08, layer: layer)
        addEyebrow(at: CGPoint(x: s * 0.07, y: s * 0.6), width: s * 0.08, layer: layer)

        // 眼睛
        addEye(at: CGPoint(x: -s * 0.07, y: s * 0.54), size: s * 0.05, layer: layer)
        addEye(at: CGPoint(x: s * 0.07, y: s * 0.54), size: s * 0.05, layer: layer)

        // 鼻子
        let nose = SKShapeNode(triangleOfSize: s * 0.04)
        nose.fillColor = skinColor.withAlphaComponent(0.7)
        nose.strokeColor = .clear
        nose.position = CGPoint(x: 0, y: s * 0.5)
        nose.zRotation = .pi
        layer.addChild(nose)

        // 嘴巴
        addMouth(layer: layer)

        // 确保装备层存在（即使为空）
        equipmentLayer = SKNode()
        equipmentLayer.name = "equipmentLayer"
        equipmentLayer.zPosition = 5
        addChild(equipmentLayer)
    }

    private func addEyebrow(at position: CGPoint, width: CGFloat, layer: SKNode) {
        let eyebrow = SKShapeNode(rectOf: CGSize(width: width, height: 2), cornerRadius: 1)
        eyebrow.fillColor = appearance.hairColor.uiColor
        eyebrow.strokeColor = .clear
        eyebrow.position = position

        if appearance.expression == .angry {
            eyebrow.zRotation = position.x < 0 ? .pi / 8 : -.pi / 8
        } else if appearance.expression == .serious || appearance.expression == .determined {
            eyebrow.zRotation = position.x < 0 ? -.pi / 12 : .pi / 12
        }

        layer.addChild(eyebrow)
    }

    private func addEye(at position: CGPoint, size: CGFloat, layer: SKNode) {
        let eyeWhite = SKShapeNode(circleOfRadius: size)
        eyeWhite.fillColor = .white
        eyeWhite.strokeColor = .black
        eyeWhite.lineWidth = 0.5
        eyeWhite.position = position
        layer.addChild(eyeWhite)

        let pupil = SKShapeNode(circleOfRadius: size * 0.5)
        pupil.fillColor = appearance.eyeColor.uiColor
        pupil.position = position
        layer.addChild(pupil)

        if appearance.expression == .angry {
            let eyelid = SKShapeNode(rectOf: CGSize(width: size * 2.2, height: size * 0.8))
            eyelid.fillColor = appearance.skinColor.uiColor.withAlphaComponent(0.8)
            eyelid.position = CGPoint(x: position.x, y: position.y + size * 0.4)
            layer.addChild(eyelid)
        }
    }

    private func addMouth(layer: SKNode) {
        let s = bodySize
        let path = CGMutablePath()

        switch appearance.expression {
        case .smile:
            path.addArc(center: CGPoint(x: 0, y: s * 0.44),
                       radius: s * 0.05,
                       startAngle: .pi,
                       endAngle: 0,
                       clockwise: true)
            let mouth = SKShapeNode(path: path)
            mouth.strokeColor = .red
            mouth.lineWidth = 2
            mouth.fillColor = .clear
            layer.addChild(mouth)

        case .angry:
            path.addArc(center: CGPoint(x: 0, y: s * 0.48),
                       radius: s * 0.05,
                       startAngle: 0,
                       endAngle: .pi,
                       clockwise: true)
            let mouth = SKShapeNode(path: path)
            mouth.strokeColor = .black
            mouth.lineWidth = 2
            mouth.fillColor = .clear
            layer.addChild(mouth)

        case .serious, .determined:
            let mouth = SKShapeNode(rectOf: CGSize(width: s * 0.08, height: 2), cornerRadius: 1)
            mouth.fillColor = .black
            mouth.position = CGPoint(x: 0, y: s * 0.45)
            layer.addChild(mouth)

        case .neutral:
            let mouth = SKShapeNode(rectOf: CGSize(width: s * 0.06, height: 1.5), cornerRadius: 1)
            mouth.fillColor = UIColor.black.withAlphaComponent(0.6)
            mouth.position = CGPoint(x: 0, y: s * 0.45)
            layer.addChild(mouth)
        }
    }

    // MARK: - 外观更新

    func updateAppearance(equipped: [EquipmentSlot: Equipment], appearance: CharacterAppearance? = nil) {
        let newAppearance = appearance ?? self.appearance
        let needRebuildBody = newAppearance.skinColor != self.appearance.skinColor
                              || newAppearance.hairColor != self.appearance.hairColor
                              || newAppearance.eyeColor != self.appearance.eyeColor
                              || newAppearance.expression != self.appearance.expression
                              || newAppearance.muscleLevel != self.appearance.muscleLevel

        if needRebuildBody {
            self.appearance = newAppearance
            buildBody()
        } else if let appearance = appearance {
            self.appearance = appearance
        }

        // 直接清理并重建装备层
        equipmentLayer.removeAllChildren()
        rebuildEquipmentLayer(equipped: equipped)
    }

    private func rebuildEquipmentLayer(equipped: [EquipmentSlot: Equipment]) {
        guard equipmentLayer != nil else { return }
        let s = bodySize

        // 裤子
        if let pants = equipped[.pants] {
            leftLeg.fillColor = armorColor(for: pants.element)
            rightLeg.fillColor = armorColor(for: pants.element)
        } else {
            leftLeg.fillColor = .darkGray
            rightLeg.fillColor = .darkGray
        }

        // 衣服
        if let armor = equipped[.armor] {
            body.fillColor = armorColor(for: armor.element)
            let armorPlate = SKShapeNode(rectOf: CGSize(width: s * 0.4 * appearance.muscleLevel.bodyWidthMultiplier,
                                                        height: s * 0.5), cornerRadius: s * 0.04)
            armorPlate.fillColor = armorColor(for: armor.element).withAlphaComponent(0.5)
            armorPlate.strokeColor = UIColor.black
            armorPlate.lineWidth = 1
            armorPlate.position = CGPoint(x: 0, y: s * 0.15)
            equipmentLayer.addChild(armorPlate)
        } else {
            body.fillColor = .systemBlue
        }

        // 头盔
        if let helmet = equipped[.helmet] {
            let helmetShape = SKShapeNode(ellipseIn: CGRect(x: -s * 0.22, y: s * 0.58, width: s * 0.44, height: s * 0.22))
            helmetShape.fillColor = armorColor(for: helmet.element)
            helmetShape.strokeColor = .black
            helmetShape.lineWidth = 1
            equipmentLayer.addChild(helmetShape)

            let plume = SKShapeNode(triangleOfSize: s * 0.1)
            plume.fillColor = elementColor(for: helmet.element)
            plume.position = CGPoint(x: 0, y: s * 0.8)
            plume.zRotation = .pi
            equipmentLayer.addChild(plume)
        }

        // 项链
        if equipped[.necklace] != nil {
            let necklace = SKShapeNode(circleOfRadius: s * 0.06)
            necklace.fillColor = .yellow
            necklace.strokeColor = .orange
            necklace.lineWidth = 1
            necklace.position = CGPoint(x: 0, y: s * 0.38)
            equipmentLayer.addChild(necklace)
        }

        // 戒指
        if equipped[.ring] != nil {
            let ring = SKShapeNode(circleOfRadius: s * 0.04)
            ring.fillColor = .clear
            ring.strokeColor = .yellow
            ring.lineWidth = 2
            ring.position = CGPoint(x: s * 0.28, y: s * 0.05)
            equipmentLayer.addChild(ring)
        }

        // 鞋子
        if let boots = equipped[.boots] {
            let leftBoot = SKShapeNode(ellipseIn: CGRect(x: -s * 0.15, y: -s * 0.58, width: s * 0.14, height: s * 0.08))
            leftBoot.fillColor = armorColor(for: boots.element)
            leftBoot.strokeColor = .black
            leftBoot.lineWidth = 1
            equipmentLayer.addChild(leftBoot)

            let rightBoot = SKShapeNode(ellipseIn: CGRect(x: s * 0.01, y: -s * 0.58, width: s * 0.14, height: s * 0.08))
            rightBoot.fillColor = armorColor(for: boots.element)
            rightBoot.strokeColor = .black
            rightBoot.lineWidth = 1
            equipmentLayer.addChild(rightBoot)
        }

        // 武器
        if let weapon = equipped[.weapon] {
            addWeapon(weapon: weapon, to: equipmentLayer)
        }
    }

    private func addWeapon(weapon: Equipment, to layer: SKNode) {
        let s = bodySize
        let color = elementColor(for: weapon.element)

        let weaponName = weapon.slot.baseName
        if weaponName.contains("斧") || weapon.adjectives.contains(where: { $0.displayName.contains("斧") }) {
            let handle = SKShapeNode(rectOf: CGSize(width: s * 0.06, height: s * 0.45))
            handle.fillColor = .brown
            handle.position = CGPoint(x: s * 0.38, y: s * 0.1)
            handle.zRotation = .pi / 8
            layer.addChild(handle)

            let blade = SKShapeNode(triangleOfSize: s * 0.18)
            blade.fillColor = color
            blade.position = CGPoint(x: s * 0.45, y: s * 0.32)
            blade.zRotation = .pi / 8
            layer.addChild(blade)
        } else if weapon.element == .wood || weapon.element == .water {
            let staff = SKShapeNode(rectOf: CGSize(width: s * 0.05, height: s * 0.7))
            staff.fillColor = .brown
            staff.position = CGPoint(x: s * 0.38, y: s * 0.1)
            staff.zRotation = .pi / 12
            layer.addChild(staff)

            let gem = SKShapeNode(circleOfRadius: s * 0.08)
            gem.fillColor = color
            gem.position = CGPoint(x: s * 0.42, y: s * 0.45)
            layer.addChild(gem)
        } else {
            let blade = SKShapeNode(rectOf: CGSize(width: s * 0.08, height: s * 0.5))
            blade.fillColor = color
            blade.strokeColor = .white
            blade.position = CGPoint(x: s * 0.35, y: s * 0.15)
            blade.zRotation = .pi / 6
            blade.name = "weaponBlade"
            layer.addChild(blade)

            let hilt = SKShapeNode(rectOf: CGSize(width: s * 0.12, height: s * 0.04))
            hilt.fillColor = .brown
            hilt.position = CGPoint(x: s * 0.35, y: s * 0.02)
            hilt.zRotation = .pi / 6
            layer.addChild(hilt)

            let pommel = SKShapeNode(circleOfRadius: s * 0.03)
            pommel.fillColor = .yellow
            pommel.position = CGPoint(x: s * 0.35, y: -s * 0.05)
            layer.addChild(pommel)
        }
    }

    // MARK: - 动作系统

    func setWalking(_ walking: Bool) {
        if isWalking == walking { return }
        isWalking = walking

        if walking {
            startWalkAnimation()
        } else {
            stopWalkAnimation()
        }
    }

    private func startWalkAnimation() {
        let duration = 0.25

        // 左腿摆动
        let leftLegSwing = SKAction.sequence([
            SKAction.rotate(byAngle: .pi / 8, duration: duration),
            SKAction.rotate(byAngle: -.pi / 4, duration: duration),
            SKAction.rotate(byAngle: .pi / 8, duration: duration)
        ])
        leftLeg.run(SKAction.repeatForever(leftLegSwing), withKey: walkActionKey + "_leftLeg")

        // 右腿反向摆动
        let rightLegSwing = SKAction.sequence([
            SKAction.rotate(byAngle: -.pi / 8, duration: duration),
            SKAction.rotate(byAngle: .pi / 4, duration: duration),
            SKAction.rotate(byAngle: -.pi / 8, duration: duration)
        ])
        rightLeg.run(SKAction.repeatForever(rightLegSwing), withKey: walkActionKey + "_rightLeg")

        // 身体轻微上下起伏
        let bodyBounce = SKAction.sequence([
            SKAction.moveBy(x: 0, y: bodySize * 0.03, duration: duration),
            SKAction.moveBy(x: 0, y: -bodySize * 0.03, duration: duration),
            SKAction.moveBy(x: 0, y: bodySize * 0.03, duration: duration),
            SKAction.moveBy(x: 0, y: -bodySize * 0.03, duration: duration)
        ])
        bodyLayer.run(SKAction.repeatForever(bodyBounce), withKey: walkActionKey + "_body")
    }

    private func stopWalkAnimation() {
        leftLeg.removeAction(forKey: walkActionKey + "_leftLeg")
        rightLeg.removeAction(forKey: walkActionKey + "_rightLeg")
        bodyLayer.removeAction(forKey: walkActionKey + "_body")

        leftLeg.zRotation = 0
        rightLeg.zRotation = 0
        bodyLayer.position = .zero
    }

    func playAttackAnimation() {
        removeAction(forKey: attackActionKey)
        rightArm.removeAction(forKey: attackActionKey)
        body.removeAction(forKey: attackActionKey)

        let armSwing = SKAction.sequence([
            SKAction.rotate(toAngle: -.pi / 3, duration: 0.08),
            SKAction.rotate(toAngle: .pi / 2, duration: 0.15),
            SKAction.rotate(toAngle: 0, duration: 0.1)
        ])

        let bodyLean = SKAction.sequence([
            SKAction.moveBy(x: bodySize * 0.05, y: 0, duration: 0.1),
            SKAction.moveBy(x: -bodySize * 0.05, y: 0, duration: 0.23)
        ])

        rightArm.run(armSwing, withKey: attackActionKey)
        body.run(bodyLean, withKey: attackActionKey)
    }

    func playSkillAnimation(_ skill: Skill) {
        switch skill.effect {
        case .heavyStrike:
            playHeavyStrikeAnimation()
        case .whirlwind:
            playWhirlwindAnimation()
        case .charge:
            playChargeAnimation()
        case .elementalBurst:
            playElementalBurstAnimation()
        }
    }

    private func playHeavyStrikeAnimation() {
        let armSwing = SKAction.sequence([
            SKAction.rotate(toAngle: -.pi / 2, duration: 0.12),
            SKAction.rotate(toAngle: .pi / 2, duration: 0.2),
            SKAction.rotate(toAngle: 0, duration: 0.1)
        ])
        let bodyLeap = SKAction.sequence([
            SKAction.moveBy(x: 0, y: bodySize * 0.1, duration: 0.1),
            SKAction.moveBy(x: 0, y: -bodySize * 0.1, duration: 0.32)
        ])
        rightArm.run(armSwing, withKey: skillActionKey)
        body.run(bodyLeap, withKey: skillActionKey)
    }

    private func playWhirlwindAnimation() {
        let spin = SKAction.rotate(byAngle: .pi * 4, duration: 0.5)
        let reset = SKAction.rotate(toAngle: 0, duration: 0.1)
        bodyLayer.run(SKAction.sequence([spin, reset]), withKey: skillActionKey)
    }

    private func playChargeAnimation() {
        let lean = SKAction.sequence([
            SKAction.moveBy(x: bodySize * 0.15, y: 0, duration: 0.15),
            SKAction.moveBy(x: -bodySize * 0.15, y: 0, duration: 0.2)
        ])
        let armThrust = SKAction.sequence([
            SKAction.rotate(toAngle: .pi / 3, duration: 0.1),
            SKAction.rotate(toAngle: 0, duration: 0.25)
        ])
        bodyLayer.run(lean, withKey: skillActionKey)
        rightArm.run(armThrust, withKey: skillActionKey)
    }

    private func playElementalBurstAnimation() {
        let raise = SKAction.sequence([
            SKAction.moveBy(x: 0, y: bodySize * 0.1, duration: 0.2),
            SKAction.moveBy(x: 0, y: -bodySize * 0.1, duration: 0.3)
        ])
        let cast = SKAction.sequence([
            SKAction.rotate(toAngle: .pi, duration: 0.2),
            SKAction.rotate(toAngle: 0, duration: 0.3)
        ])
        bodyLayer.run(raise, withKey: skillActionKey)
        rightArm.run(cast, withKey: skillActionKey)
    }

    // MARK: - 颜色工具

    private func elementColor(for element: Element) -> UIColor {
        switch element {
        case .metal: return .systemYellow
        case .wood: return .systemGreen
        case .water: return .systemBlue
        case .fire: return .systemRed
        case .earth: return .brown
        }
    }

    private func armorColor(for element: Element) -> UIColor {
        switch element {
        case .metal: return SKColor(red: 0.75, green: 0.75, blue: 0.7, alpha: 1.0)
        case .wood: return SKColor(red: 0.2, green: 0.55, blue: 0.25, alpha: 1.0)
        case .water: return SKColor(red: 0.2, green: 0.4, blue: 0.7, alpha: 1.0)
        case .fire: return SKColor(red: 0.7, green: 0.2, blue: 0.15, alpha: 1.0)
        case .earth: return SKColor(red: 0.5, green: 0.4, blue: 0.25, alpha: 1.0)
        }
    }
}

private extension SKShapeNode {
    convenience init(triangleOfSize size: CGFloat) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: size))
        path.addLine(to: CGPoint(x: -size / 2, y: -size / 2))
        path.addLine(to: CGPoint(x: size / 2, y: -size / 2))
        path.closeSubpath()
        self.init(path: path)
        self.fillColor = .gray
        self.strokeColor = .black
    }
}
