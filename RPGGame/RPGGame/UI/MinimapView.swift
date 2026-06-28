import SwiftUI

struct MinimapView: View {
    @ObservedObject var gameState: GameState
    let size: CGFloat = 120

    var body: some View {
        Canvas { context, canvasSize in
            let mapSize = gameState.mapSize
            guard mapSize.width > 0, mapSize.height > 0 else { return }

            let scaleX = canvasSize.width / mapSize.width
            let scaleY = canvasSize.height / mapSize.height

            // SwiftUI Canvas 坐标系原点在左上角，y 轴向下；
            // 游戏世界（SpriteKit）原点在左下角，y 轴向上。
            // 因此小地图的 y 坐标需要翻转。
            func mapY(_ worldY: CGFloat) -> CGFloat {
                canvasSize.height - worldY * scaleY
            }

            // 背景
            context.fill(
                Path(CGRect(origin: .zero, size: canvasSize)),
                with: .color(Color(red: 0.1, green: 0.35, blue: 0.1).opacity(0.8))
            )

            // 河流
            for river in gameState.mapRivers {
                let rect = CGRect(
                    x: river.origin.x * scaleX,
                    y: mapY(river.origin.y + river.height),
                    width: river.width * scaleX,
                    height: river.height * scaleY
                )
                context.fill(Path(rect), with: .color(.blue.opacity(0.5)))
            }

            // 障碍物（山脉/建筑）
            for obstacle in gameState.mapObstacles {
                let rect = CGRect(
                    x: obstacle.origin.x * scaleX,
                    y: mapY(obstacle.origin.y + obstacle.height),
                    width: obstacle.width * scaleX,
                    height: obstacle.height * scaleY
                )
                context.fill(Path(rect), with: .color(.brown))
            }

            // 怪物
            for monster in gameState.monsters where !monster.isDead {
                let point = CGPoint(
                    x: monster.position.x * scaleX,
                    y: mapY(monster.position.y)
                )
                let dot = Path(ellipseIn: CGRect(x: point.x - 2, y: point.y - 2, width: 4, height: 4))
                context.fill(dot, with: .color(monster.element.displayColor))
            }

            // 玩家
            let playerPoint = CGPoint(
                x: gameState.player.position.x * scaleX,
                y: mapY(gameState.player.position.y)
            )
            let playerDot = Path(ellipseIn: CGRect(x: playerPoint.x - 3, y: playerPoint.y - 3, width: 6, height: 6))
            context.fill(playerDot, with: .color(.white))
            context.stroke(playerDot, with: .color(.yellow), lineWidth: 1)
        }
        .frame(width: size, height: size)
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.5), lineWidth: 1)
        )
    }
}
