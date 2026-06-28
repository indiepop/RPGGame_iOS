import Foundation
import CoreGraphics

enum MonsterAI {
    /// 更新单个怪物的 AI 状态与位置
    static func update(monster: inout Monster, playerPosition: CGPoint, deltaTime: TimeInterval) {
        guard !monster.isDead else { return }

        let distanceToPlayer = distance(monster.position, playerPosition)
        let distanceToSpawn = distance(monster.position, monster.spawnPosition)

        switch monster.state {
        case .patrolling:
            if distanceToPlayer < monster.detectionRadius {
                monster.state = .chasing
            } else if distanceToSpawn > monster.patrolRadius {
                monster.state = .returning
            } else if Int.random(in: 0...100) < 3 {
                // 随机巡逻到出生点附近一个新位置
                let angle = Double.random(in: 0...(2 * .pi))
                let radius = Double.random(in: 0...Double(monster.patrolRadius))
                let target = CGPoint(
                    x: monster.spawnPosition.x + CGFloat(cos(angle) * radius),
                    y: monster.spawnPosition.y + CGFloat(sin(angle) * radius)
                )
                move(&monster, towards: target, deltaTime: deltaTime)
            }

        case .chasing:
            if distanceToPlayer > monster.detectionRadius * 1.5 {
                monster.state = .returning
            } else if distanceToPlayer <= monster.attackRadius {
                monster.state = .attacking
            } else {
                move(&monster, towards: playerPosition, deltaTime: deltaTime)
            }

        case .attacking:
            if distanceToPlayer > monster.attackRadius * 1.5 {
                monster.state = .chasing
            }

        case .returning:
            if distanceToSpawn < 10 {
                monster.state = .patrolling
            } else {
                move(&monster, towards: monster.spawnPosition, deltaTime: deltaTime)
            }

        case .dead:
            break
        }
    }

    private static func move(_ monster: inout Monster, towards target: CGPoint, deltaTime: TimeInterval) {
        let dx = target.x - monster.position.x
        let dy = target.y - monster.position.y
        let distance = hypot(dx, dy)
        guard distance > 1 else { return }

        let moveDistance = CGFloat(monster.speed) * CGFloat(deltaTime)
        let ratio = min(moveDistance / distance, 1.0)
        monster.position.x += dx * ratio
        monster.position.y += dy * ratio
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }
}
