import SpriteKit

struct MapData {
    let obstacles: [CGRect]
    let rivers: [CGRect]
    let trees: [CGPoint]
}

enum MapGenerator {
    /// 生成随机地图元素：山脉、河流、建筑、树木，并返回碰撞数据
    static func generateMap(in scene: SKScene) -> MapData {
        let mountains = generateMountains(in: scene, count: 12)
        let rivers = generateRivers(in: scene, count: 3)
        let buildings = generateBuildings(in: scene, count: 6)
        let trees = generateTrees(in: scene, count: 40)

        var obstacles: [CGRect] = []
        obstacles.append(contentsOf: mountains)
        obstacles.append(contentsOf: buildings)

        return MapData(obstacles: obstacles, rivers: rivers, trees: trees)
    }

    @discardableResult
    private static func generateMountains(in scene: SKScene, count: Int) -> [CGRect] {
        var rects: [CGRect] = []
        for _ in 0..<count {
            let width = CGFloat.random(in: 60...120)
            let height = CGFloat.random(in: 80...150)
            let x = CGFloat.random(in: 60...(scene.size.width - 60))
            let y = CGFloat.random(in: 60...(scene.size.height - 60))

            let mountainGroup = SKNode()
            mountainGroup.position = CGPoint(x: x, y: y)
            mountainGroup.zPosition = -1

            // 山体：深棕色
            let bodyPath = CGMutablePath()
            bodyPath.move(to: CGPoint(x: 0, y: height / 2))
            bodyPath.addLine(to: CGPoint(x: -width / 2, y: -height / 2))
            bodyPath.addLine(to: CGPoint(x: width / 2, y: -height / 2))
            bodyPath.closeSubpath()
            let body = SKShapeNode(path: bodyPath)
            body.fillColor = SKColor(red: 0.35, green: 0.25, blue: 0.18, alpha: 1.0)
            body.strokeColor = SKColor(red: 0.25, green: 0.18, blue: 0.12, alpha: 1.0)
            body.lineWidth = 2
            mountainGroup.addChild(body)

            // 山腰：中棕色
            let midHeight = height * 0.35
            let midWidth = width * 0.55
            let midPath = CGMutablePath()
            midPath.move(to: CGPoint(x: 0, y: height / 2))
            midPath.addLine(to: CGPoint(x: -midWidth / 2, y: -height / 2 + midHeight))
            midPath.addLine(to: CGPoint(x: midWidth / 2, y: -height / 2 + midHeight))
            midPath.closeSubpath()
            let mid = SKShapeNode(path: midPath)
            mid.fillColor = SKColor(red: 0.45, green: 0.35, blue: 0.25, alpha: 1.0)
            mid.strokeColor = .clear
            mountainGroup.addChild(mid)

            // 山顶白雪
            let capHeight = height * 0.25
            let capWidth = width * 0.3
            let capPath = CGMutablePath()
            capPath.move(to: CGPoint(x: 0, y: height / 2))
            capPath.addLine(to: CGPoint(x: -capWidth / 2, y: height / 2 - capHeight))
            capPath.addLine(to: CGPoint(x: capWidth / 2, y: height / 2 - capHeight))
            capPath.closeSubpath()
            let cap = SKShapeNode(path: capPath)
            cap.fillColor = .white
            cap.strokeColor = .clear
            mountainGroup.addChild(cap)

            scene.addChild(mountainGroup)
            rects.append(CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
        }
        return rects
    }

    @discardableResult
    private static func generateRivers(in scene: SKScene, count: Int) -> [CGRect] {
        var riverRects: [CGRect] = []
        for _ in 0..<count {
            var points: [CGPoint] = []
            let startX = CGFloat.random(in: 0...scene.size.width)
            let startY = CGFloat.random(in: 0...scene.size.height)
            var point = CGPoint(x: startX, y: startY)
            points.append(point)

            let segments = Int.random(in: 4...7)
            var currentAngle = CGFloat.random(in: 0...(2 * .pi))
            for _ in 0..<segments {
                currentAngle += CGFloat.random(in: -CGFloat.pi / 3...CGFloat.pi / 3)
                let length = CGFloat.random(in: 100...250)
                point.x += cos(currentAngle) * length
                point.y += sin(currentAngle) * length
                point.x = max(0, min(scene.size.width, point.x))
                point.y = max(0, min(scene.size.height, point.y))
                points.append(point)
            }

            let riverWidth = CGFloat.random(in: 18...28)

            // 河岸（浅色）
            let bankPath = CGPath.smoothCurve(through: points, lineWidth: riverWidth + 8)
            let bank = SKShapeNode(path: bankPath)
            bank.strokeColor = SKColor(red: 0.6, green: 0.8, blue: 0.6, alpha: 0.6)
            bank.lineWidth = riverWidth + 8
            bank.lineCap = .round
            bank.lineJoin = .round
            bank.zPosition = -2
            scene.addChild(bank)

            // 河水（深色）
            let waterPath = CGPath.smoothCurve(through: points, lineWidth: riverWidth)
            let water = SKShapeNode(path: waterPath)
            water.strokeColor = SKColor(red: 0.15, green: 0.4, blue: 0.75, alpha: 0.85)
            water.lineWidth = riverWidth
            water.lineCap = .round
            water.lineJoin = .round
            water.zPosition = -1
            scene.addChild(water)

            // 记录河流碰撞矩形（简化：每段线段周围）
            for i in 0..<(points.count - 1) {
                let p1 = points[i]
                let p2 = points[i + 1]
                let minX = min(p1.x, p2.x) - riverWidth
                let maxX = max(p1.x, p2.x) + riverWidth
                let minY = min(p1.y, p2.y) - riverWidth
                let maxY = max(p1.y, p2.y) + riverWidth
                riverRects.append(CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY))
            }
        }
        return riverRects
    }

    @discardableResult
    private static func generateBuildings(in scene: SKScene, count: Int) -> [CGRect] {
        var rects: [CGRect] = []
        for _ in 0..<count {
            let width = CGFloat.random(in: 50...90)
            let height = CGFloat.random(in: 40...70)
            let x = CGFloat.random(in: 60...(scene.size.width - 60))
            let y = CGFloat.random(in: 60...(scene.size.height - 60))

            let buildingGroup = SKNode()
            buildingGroup.position = CGPoint(x: x, y: y)
            buildingGroup.zPosition = -1

            // 墙体
            let wall = SKShapeNode(rectOf: CGSize(width: width, height: height))
            wall.fillColor = SKColor(red: 0.7, green: 0.68, blue: 0.62, alpha: 1.0)
            wall.strokeColor = SKColor(red: 0.5, green: 0.48, blue: 0.42, alpha: 1.0)
            wall.lineWidth = 2
            buildingGroup.addChild(wall)

            // 屋顶
            let roofPath = CGMutablePath()
            roofPath.move(to: CGPoint(x: -width / 2 - 8, y: height / 2))
            roofPath.addLine(to: CGPoint(x: 0, y: height / 2 + height * 0.3))
            roofPath.addLine(to: CGPoint(x: width / 2 + 8, y: height / 2))
            roofPath.closeSubpath()
            let roof = SKShapeNode(path: roofPath)
            roof.fillColor = SKColor(red: 0.55, green: 0.25, blue: 0.2, alpha: 1.0)
            roof.strokeColor = SKColor(red: 0.4, green: 0.18, blue: 0.15, alpha: 1.0)
            roof.lineWidth = 2
            buildingGroup.addChild(roof)

            // 门
            let door = SKShapeNode(rectOf: CGSize(width: width * 0.2, height: height * 0.35))
            door.fillColor = SKColor(red: 0.4, green: 0.22, blue: 0.12, alpha: 1.0)
            door.position = CGPoint(x: 0, y: -height / 2 + height * 0.175)
            buildingGroup.addChild(door)

            // 窗户
            let window = SKShapeNode(rectOf: CGSize(width: width * 0.18, height: width * 0.18))
            window.fillColor = SKColor(red: 0.85, green: 0.9, blue: 0.95, alpha: 1.0)
            window.strokeColor = SKColor(red: 0.4, green: 0.38, blue: 0.32, alpha: 1.0)
            window.position = CGPoint(x: -width * 0.22, y: height * 0.05)
            buildingGroup.addChild(window)

            let window2 = SKShapeNode(rectOf: CGSize(width: width * 0.18, height: width * 0.18))
            window2.fillColor = SKColor(red: 0.85, green: 0.9, blue: 0.95, alpha: 1.0)
            window2.strokeColor = SKColor(red: 0.4, green: 0.38, blue: 0.32, alpha: 1.0)
            window2.position = CGPoint(x: width * 0.22, y: height * 0.05)
            buildingGroup.addChild(window2)

            scene.addChild(buildingGroup)
            rects.append(CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height))
        }
        return rects
    }

    @discardableResult
    private static func generateTrees(in scene: SKScene, count: Int) -> [CGPoint] {
        var positions: [CGPoint] = []
        for _ in 0..<count {
            let x = CGFloat.random(in: 20...(scene.size.width - 20))
            let y = CGFloat.random(in: 20...(scene.size.height - 20))
            positions.append(CGPoint(x: x, y: y))

            let treeGroup = SKNode()
            treeGroup.position = CGPoint(x: x, y: y)
            treeGroup.zPosition = -1

            // 树干
            let trunk = SKShapeNode(rectOf: CGSize(width: 8, height: 18))
            trunk.fillColor = SKColor(red: 0.4, green: 0.25, blue: 0.1, alpha: 1.0)
            trunk.position = CGPoint(x: 0, y: -8)
            treeGroup.addChild(trunk)

            // 树冠（三层）
            let radius = CGFloat.random(in: 12...20)
            let leaves = SKShapeNode(circleOfRadius: radius)
            leaves.fillColor = SKColor(red: 0.12, green: 0.55, blue: 0.12, alpha: 1.0)
            leaves.strokeColor = SKColor(red: 0.08, green: 0.4, blue: 0.08, alpha: 1.0)
            leaves.position = CGPoint(x: 0, y: 10)
            treeGroup.addChild(leaves)

            let topLeaves = SKShapeNode(circleOfRadius: radius * 0.6)
            topLeaves.fillColor = SKColor(red: 0.2, green: 0.65, blue: 0.15, alpha: 1.0)
            topLeaves.position = CGPoint(x: 0, y: 22)
            treeGroup.addChild(topLeaves)

            scene.addChild(treeGroup)
        }
        return positions
    }
}

// MARK: - 辅助扩展
private extension CGPath {
    static func smoothCurve(through points: [CGPoint], lineWidth: CGFloat) -> CGPath {
        guard points.count >= 2 else { return CGMutablePath() }

        let path = CGMutablePath()
        path.move(to: points[0])

        for i in 1..<points.count {
            let p0 = points[max(0, i - 1)]
            let p1 = points[i]
            let mid = CGPoint(x: (p0.x + p1.x) / 2, y: (p0.y + p1.y) / 2)
            path.addQuadCurve(to: mid, control: p0)
            path.addQuadCurve(to: p1, control: mid)
        }

        return path
    }
}
