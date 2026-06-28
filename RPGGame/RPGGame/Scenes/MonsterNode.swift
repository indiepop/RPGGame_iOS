import SpriteKit

/// 怪物外观节点，根据 AI 类型绘制不同形象，并显示名称与等级
class MonsterNode: SKNode {
    private let monster: Monster
    private let bodySize: CGFloat
    private let maxHp: Double
    private var nameLabel: SKLabelNode?
    private var badgeNode: SKShapeNode?
    private var healthBarFill: SKShapeNode?
    private let healthBarWidth: CGFloat

    init(monster: Monster, size: CGFloat) {
        self.monster = monster
        self.bodySize = size
        self.maxHp = monster.maxHp
        self.healthBarWidth = size * 0.9
        super.init()
        self.zPosition = 5
        buildAppearance()
        buildNameLabel()
        buildHealthBar()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 外观构建

    private func buildAppearance() {
        let color = uiColor(for: monster.element)

        switch monster.aiType {
        case .passive:
            buildSlime(color: color)
        case .aggressive:
            buildGoblin(color: color)
        case .fleeWhenLow:
            buildWolf(color: color)
        case .boss:
            buildDragon(color: color)
        }
    }

    /// 史莱姆：果冻状身体 + 大眼睛 + 小嘴巴
    private func buildSlime(color: UIColor) {
        let path = CGMutablePath()
        let r = bodySize * 0.4
        let w = bodySize * 0.85
        let h = bodySize * 0.7
        path.move(to: CGPoint(x: -w / 2, y: -h / 2 + r))
        path.addQuadCurve(to: CGPoint(x: -w / 2 + r, y: -h / 2), control: CGPoint(x: -w / 2, y: -h / 2))
        path.addLine(to: CGPoint(x: w / 2 - r, y: -h / 2))
        path.addQuadCurve(to: CGPoint(x: w / 2, y: -h / 2 + r), control: CGPoint(x: w / 2, y: -h / 2))
        path.addQuadCurve(to: CGPoint(x: w / 2 * 0.8, y: h / 2),
                          control: CGPoint(x: w / 2, y: h / 2 * 0.6))
        path.addQuadCurve(to: CGPoint(x: -w / 2 * 0.8, y: h / 2),
                          control: CGPoint(x: 0, y: h / 2 + r * 0.4))
        path.addQuadCurve(to: CGPoint(x: -w / 2, y: -h / 2 + r),
                          control: CGPoint(x: -w / 2, y: h / 2 * 0.6))
        path.closeSubpath()

        let body = SKShapeNode(path: path)
        body.fillColor = color
        body.strokeColor = .black
        body.lineWidth = 2
        body.name = "body"
        addChild(body)

        // 高光
        let highlight = SKShapeNode(ellipseIn: CGRect(x: -w * 0.25, y: h * 0.1, width: w * 0.35, height: h * 0.2))
        highlight.fillColor = UIColor.white.withAlphaComponent(0.35)
        highlight.strokeColor = .clear
        addChild(highlight)

        addEye(at: CGPoint(x: -bodySize * 0.12, y: bodySize * 0.05), pupilScale: 1.0)
        addEye(at: CGPoint(x: bodySize * 0.12, y: bodySize * 0.05), pupilScale: 1.0)

        let mouth = SKShapeNode(ellipseIn: CGRect(x: -bodySize * 0.08, y: -bodySize * 0.18, width: bodySize * 0.16, height: bodySize * 0.08))
        mouth.fillColor = .black
        mouth.strokeColor = .clear
        addChild(mouth)
    }

    /// 哥布林：尖耳、三角眼、獠牙、持斧
    private func buildGoblin(color: UIColor) {
        let headPath = CGMutablePath()
        let w = bodySize * 0.55
        let h = bodySize * 0.55
        headPath.move(to: CGPoint(x: 0, y: h / 2))
        headPath.addLine(to: CGPoint(x: w / 2, y: -h / 2))
        headPath.addLine(to: CGPoint(x: -w / 2, y: -h / 2))
        headPath.closeSubpath()

        let head = SKShapeNode(path: headPath)
        head.fillColor = color
        head.strokeColor = .black
        head.lineWidth = 2
        head.name = "body"
        addChild(head)

        // 尖耳
        addEar(at: CGPoint(x: -w / 2 - bodySize * 0.05, y: bodySize * 0.1), rotation: .pi / 5)
        addEar(at: CGPoint(x: w / 2 + bodySize * 0.05, y: bodySize * 0.1), rotation: -.pi / 5)

        // 三角眼
        addTriangleEye(at: CGPoint(x: -bodySize * 0.1, y: bodySize * 0.05))
        addTriangleEye(at: CGPoint(x: bodySize * 0.1, y: bodySize * 0.05))

        // 獠牙
        addFang(at: CGPoint(x: -bodySize * 0.08, y: -h / 2 + bodySize * 0.06))
        addFang(at: CGPoint(x: bodySize * 0.08, y: -h / 2 + bodySize * 0.06))

        // 小斧头
        addAxe()
    }

    /// 野狼：尖鼻、竖耳、蓬松尾巴
    private func buildWolf(color: UIColor) {
        // 身体
        let body = SKShapeNode(ellipseIn: CGRect(x: -bodySize * 0.35, y: -bodySize * 0.2, width: bodySize * 0.7, height: bodySize * 0.45))
        body.fillColor = color
        body.strokeColor = .black
        body.lineWidth = 2
        body.name = "body"
        addChild(body)

        // 头部（尖鼻）
        let headPath = CGMutablePath()
        headPath.move(to: CGPoint(x: bodySize * 0.25, y: bodySize * 0.3))
        headPath.addLine(to: CGPoint(x: bodySize * 0.55, y: bodySize * 0.05))
        headPath.addLine(to: CGPoint(x: bodySize * 0.25, y: -bodySize * 0.1))
        headPath.closeSubpath()
        let head = SKShapeNode(path: headPath)
        head.fillColor = color
        head.strokeColor = .black
        head.lineWidth = 2
        addChild(head)

        // 耳朵
        addEar(at: CGPoint(x: bodySize * 0.18, y: bodySize * 0.38), rotation: .pi / 8)
        addEar(at: CGPoint(x: bodySize * 0.35, y: bodySize * 0.32), rotation: 0)

        // 眼睛
        addEye(at: CGPoint(x: bodySize * 0.32, y: bodySize * 0.12), pupilScale: 0.9)

        // 尾巴
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: -bodySize * 0.35, y: bodySize * 0.05))
        tailPath.addQuadCurve(to: CGPoint(x: -bodySize * 0.6, y: bodySize * 0.25),
                              control: CGPoint(x: -bodySize * 0.55, y: -bodySize * 0.05))
        let tail = SKShapeNode(path: tailPath)
        tail.strokeColor = .black
        tail.lineWidth = 6
        tail.lineCap = .round
        addChild(tail)
    }

    /// 巨龙：大头、角、翅膀、尾巴
    private func buildDragon(color: UIColor) {
        let body = SKShapeNode(circleOfRadius: bodySize * 0.42)
        body.fillColor = color
        body.strokeColor = .black
        body.lineWidth = 3
        body.name = "body"
        addChild(body)

        // 腹部鳞片
        for i in 0..<3 {
            let scale = SKShapeNode(circleOfRadius: bodySize * 0.08)
            scale.fillColor = color.withAlphaComponent(0.5)
            scale.strokeColor = .black
            scale.position = CGPoint(x: 0, y: -bodySize * 0.15 + CGFloat(i) * bodySize * 0.12)
            addChild(scale)
        }

        // 龙头
        let headPath = CGMutablePath()
        headPath.move(to: CGPoint(x: bodySize * 0.35, y: bodySize * 0.2))
        headPath.addLine(to: CGPoint(x: bodySize * 0.75, y: 0))
        headPath.addLine(to: CGPoint(x: bodySize * 0.35, y: -bodySize * 0.2))
        headPath.closeSubpath()
        let head = SKShapeNode(path: headPath)
        head.fillColor = color
        head.strokeColor = .black
        head.lineWidth = 2
        addChild(head)

        // 龙角
        addHorn(at: CGPoint(x: bodySize * 0.4, y: bodySize * 0.25), rotation: .pi / 6)
        addHorn(at: CGPoint(x: bodySize * 0.5, y: bodySize * 0.28), rotation: .pi / 8)

        // 龙眼
        addEye(at: CGPoint(x: bodySize * 0.55, y: bodySize * 0.05), pupilScale: 1.1)

        // 翅膀
        addWing(at: CGPoint(x: -bodySize * 0.25, y: bodySize * 0.15), side: -1)
        addWing(at: CGPoint(x: bodySize * 0.25, y: bodySize * 0.15), side: 1)

        // 尾巴
        let tailPath = CGMutablePath()
        tailPath.move(to: CGPoint(x: -bodySize * 0.4, y: 0))
        tailPath.addQuadCurve(to: CGPoint(x: -bodySize * 0.9, y: bodySize * 0.25),
                              control: CGPoint(x: -bodySize * 0.75, y: -bodySize * 0.15))
        let tail = SKShapeNode(path: tailPath)
        tail.strokeColor = .black
        tail.lineWidth = 8
        tail.lineCap = .round
        addChild(tail)
    }

    // MARK: - 名称与等级标签

    private func buildNameLabel() {
        let text = "Lv.\(monster.level) \(monster.name)"

        let label = SKLabelNode(text: text)
        label.fontSize = 12
        label.fontColor = .white
        label.fontName = "HelveticaNeue-Bold"
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.position = CGPoint(x: 0, y: bodySize * 0.72)
        label.name = "nameLabel"
        self.nameLabel = label

        // 计算背景尺寸
        let approxWidth = CGFloat(text.count) * label.fontSize * 0.62
        let badgeHeight = label.fontSize * 1.6
        let badge = SKShapeNode(rectOf: CGSize(width: approxWidth + 12, height: badgeHeight), cornerRadius: 6)
        badge.fillColor = UIColor.black.withAlphaComponent(0.65)
        badge.strokeColor = rarityStrokeColor()
        badge.lineWidth = 1.5
        badge.position = label.position
        badge.name = "badge"
        badge.zPosition = -1
        self.badgeNode = badge

        addChild(badge)
        addChild(label)
    }

    /// 构建血条：黑色背景 + 按血量比例缩放的彩色填充
    private func buildHealthBar() {
        let barHeight: CGFloat = 6
        let yPosition = bodySize * 0.54

        let background = SKShapeNode(rectOf: CGSize(width: healthBarWidth + 2, height: barHeight + 2), cornerRadius: 2)
        background.fillColor = UIColor.black.withAlphaComponent(0.7)
        background.strokeColor = .clear
        background.position = CGPoint(x: 0, y: yPosition)
        background.name = "healthBarBackground"
        addChild(background)

        let fill = SKShapeNode(rectOf: CGSize(width: healthBarWidth, height: barHeight), cornerRadius: 2)
        fill.fillColor = healthBarColor(ratio: 1.0)
        fill.strokeColor = .clear
        fill.position = CGPoint(x: 0, y: yPosition)
        fill.name = "healthBarFill"
        self.healthBarFill = fill
        addChild(fill)

        update(hp: monster.hp)
    }

    /// 根据当前血量更新血条长度与颜色
    func update(hp: Double) {
        let ratio = CGFloat(max(0, min(1, hp / maxHp)))
        guard let fill = healthBarFill else { return }

        let barHeight: CGFloat = 6
        let newWidth = healthBarWidth * ratio
        let path = CGMutablePath()
        let cornerRadius: CGFloat = 2
        let halfHeight = barHeight / 2
        let halfWidth = newWidth / 2

        path.move(to: CGPoint(x: -halfWidth + cornerRadius, y: halfHeight))
        path.addLine(to: CGPoint(x: halfWidth - cornerRadius, y: halfHeight))
        path.addQuadCurve(to: CGPoint(x: halfWidth, y: halfHeight - cornerRadius), control: CGPoint(x: halfWidth, y: halfHeight))
        path.addLine(to: CGPoint(x: halfWidth, y: -halfHeight + cornerRadius))
        path.addQuadCurve(to: CGPoint(x: halfWidth - cornerRadius, y: -halfHeight), control: CGPoint(x: halfWidth, y: -halfHeight))
        path.addLine(to: CGPoint(x: -halfWidth + cornerRadius, y: -halfHeight))
        path.addQuadCurve(to: CGPoint(x: -halfWidth, y: -halfHeight + cornerRadius), control: CGPoint(x: -halfWidth, y: -halfHeight))
        path.addLine(to: CGPoint(x: -halfWidth, y: halfHeight - cornerRadius))
        path.addQuadCurve(to: CGPoint(x: -halfWidth + cornerRadius, y: halfHeight), control: CGPoint(x: -halfWidth, y: halfHeight))
        path.closeSubpath()

        fill.path = path
        fill.fillColor = healthBarColor(ratio: ratio)
    }

    private func healthBarColor(ratio: CGFloat) -> UIColor {
        if ratio > 0.6 {
            return UIColor(red: 0.2, green: 0.85, blue: 0.25, alpha: 1.0)
        } else if ratio > 0.3 {
            return UIColor(red: 1.0, green: 0.75, blue: 0.1, alpha: 1.0)
        } else {
            return UIColor(red: 0.95, green: 0.2, blue: 0.2, alpha: 1.0)
        }
    }

    // MARK: - 辅助部件

    private func addEye(at position: CGPoint, pupilScale: CGFloat) {
        let eye = SKShapeNode(circleOfRadius: bodySize * 0.07)
        eye.fillColor = .white
        eye.strokeColor = .black
        eye.lineWidth = 1
        eye.position = position
        addChild(eye)

        let pupil = SKShapeNode(circleOfRadius: bodySize * 0.035 * pupilScale)
        pupil.fillColor = .black
        pupil.position = position
        addChild(pupil)
    }

    private func addTriangleEye(at position: CGPoint) {
        let size = bodySize * 0.08
        let path = CGMutablePath()
        path.move(to: CGPoint(x: position.x, y: position.y + size))
        path.addLine(to: CGPoint(x: position.x - size * 0.8, y: position.y - size * 0.5))
        path.addLine(to: CGPoint(x: position.x + size * 0.8, y: position.y - size * 0.5))
        path.closeSubpath()
        let eye = SKShapeNode(path: path)
        eye.fillColor = .red
        eye.strokeColor = .black
        addChild(eye)
    }

    private func addEar(at position: CGPoint, rotation: CGFloat) {
        let size = bodySize * 0.18
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: size))
        path.addLine(to: CGPoint(x: -size / 2, y: -size / 2))
        path.addLine(to: CGPoint(x: size / 2, y: -size / 2))
        path.closeSubpath()
        let ear = SKShapeNode(path: path)
        ear.fillColor = monsterElementColor().withAlphaComponent(0.9)
        ear.strokeColor = .black
        ear.position = position
        ear.zRotation = rotation
        addChild(ear)
    }

    private func addFang(at position: CGPoint) {
        let size = bodySize * 0.08
        let path = CGMutablePath()
        path.move(to: CGPoint(x: position.x, y: position.y))
        path.addLine(to: CGPoint(x: position.x - size / 3, y: position.y - size))
        path.addLine(to: CGPoint(x: position.x + size / 3, y: position.y - size))
        path.closeSubpath()
        let fang = SKShapeNode(path: path)
        fang.fillColor = .white
        fang.strokeColor = .black
        addChild(fang)
    }

    private func addAxe() {
        let handle = SKShapeNode(rectOf: CGSize(width: 4, height: bodySize * 0.5))
        handle.fillColor = .brown
        handle.strokeColor = .black
        handle.position = CGPoint(x: bodySize * 0.35, y: -bodySize * 0.1)
        handle.zRotation = .pi / 6
        addChild(handle)

        let bladePath = CGMutablePath()
        let bw = bodySize * 0.22
        let bh = bodySize * 0.18
        bladePath.move(to: CGPoint(x: 0, y: bh / 2))
        bladePath.addQuadCurve(to: CGPoint(x: bw, y: 0), control: CGPoint(x: bw, y: bh))
        bladePath.addQuadCurve(to: CGPoint(x: 0, y: -bh / 2), control: CGPoint(x: bw, y: -bh))
        bladePath.addLine(to: CGPoint(x: -bw * 0.2, y: -bh / 2))
        bladePath.addLine(to: CGPoint(x: -bw * 0.2, y: bh / 2))
        bladePath.closeSubpath()
        let blade = SKShapeNode(path: bladePath)
        blade.fillColor = .lightGray
        blade.strokeColor = .black
        blade.position = CGPoint(x: bodySize * 0.45, y: bodySize * 0.05)
        blade.zRotation = .pi / 6
        addChild(blade)
    }

    private func addHorn(at position: CGPoint, rotation: CGFloat) {
        let size = bodySize * 0.18
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: -size * 0.25, y: size))
        path.addLine(to: CGPoint(x: size * 0.15, y: size * 0.3))
        path.closeSubpath()
        let horn = SKShapeNode(path: path)
        horn.fillColor = .darkGray
        horn.strokeColor = .black
        horn.position = position
        horn.zRotation = rotation
        addChild(horn)
    }

    private func addWing(at position: CGPoint, side: CGFloat) {
        let path = CGMutablePath()
        let w = bodySize * 0.55
        let h = bodySize * 0.35
        path.move(to: CGPoint(x: 0, y: 0))
        path.addQuadCurve(to: CGPoint(x: side * w, y: h / 2), control: CGPoint(x: side * w * 0.6, y: h))
        path.addQuadCurve(to: CGPoint(x: side * w * 0.8, y: -h / 2), control: CGPoint(x: side * w * 1.1, y: 0))
        path.closeSubpath()
        let wing = SKShapeNode(path: path)
        wing.fillColor = monsterElementColor().withAlphaComponent(0.75)
        wing.strokeColor = .black
        wing.lineWidth = 2
        wing.position = position
        addChild(wing)
    }

    // MARK: - 颜色与工具

    private func uiColor(for element: Element) -> UIColor {
        switch element {
        case .metal: return .systemYellow
        case .wood: return .systemGreen
        case .water: return .systemBlue
        case .fire: return .systemRed
        case .earth: return .brown
        }
    }

    private func monsterElementColor() -> UIColor {
        uiColor(for: monster.element)
    }

    private func rarityStrokeColor() -> UIColor {
        switch monster.level {
        case 0..<5: return .white
        case 5..<10: return .green
        case 10..<15: return .cyan
        case 15..<20: return .yellow
        default: return .red
        }
    }

    // MARK: - 动画

    /// 播放受击闪烁
    func flash() {
        let originalColors: [(SKShapeNode, UIColor)] = children
            .compactMap { $0 as? SKShapeNode }
            .map { ($0, $0.fillColor) }

        let flashWhite = SKAction.run { [weak self] in
            self?.children.compactMap { $0 as? SKShapeNode }.forEach {
                if $0.name != "badge" {
                    $0.fillColor = .white
                }
            }
        }
        let restore = SKAction.run { [weak self] in
            guard let self = self else { return }
            for (shape, color) in originalColors where shape.parent != nil {
                shape.fillColor = color
            }
        }
        run(SKAction.sequence([flashWhite, SKAction.wait(forDuration: 0.05), restore]))
    }

    /// 播放死亡动画并回调
    func playDeathAnimation(completion: @escaping () -> Void) {
        let scaleUp = SKAction.scale(to: 1.2, duration: 0.1)
        let fadeOut = SKAction.fadeOut(withDuration: 0.3)
        let scaleDown = SKAction.scale(to: 0.1, duration: 0.3)
        let group = SKAction.group([fadeOut, scaleDown])
        run(SKAction.sequence([scaleUp, group, SKAction.run(completion)]))
    }
}

// MARK: - 辅助形状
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

    convenience init(diamondOfSize size: CGFloat) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: size))
        path.addLine(to: CGPoint(x: size / 2, y: 0))
        path.addLine(to: CGPoint(x: 0, y: -size / 2))
        path.addLine(to: CGPoint(x: -size / 2, y: 0))
        path.closeSubpath()
        self.init(path: path)
        self.fillColor = .gray
        self.strokeColor = .black
    }
}
