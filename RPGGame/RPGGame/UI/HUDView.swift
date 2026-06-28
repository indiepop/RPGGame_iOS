import SwiftUI

struct HUDView: View {
    @ObservedObject var gameState: GameState

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Lv.\(gameState.player.level)")
                    .font(.headline)
                Spacer()
                Text("金币: \(gameState.player.gold)")
                    .font(.headline)
            }
            ProgressView(value: gameState.player.hp, total: gameState.player.maxHp) {
                Text("HP")
            }
            .tint(.red)
            ProgressView(value: Double(gameState.player.exp), total: Double(gameState.player.expToNextLevel)) {
                Text("EXP")
            }
            .tint(.green)
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(12)
        .padding()
    }
}
