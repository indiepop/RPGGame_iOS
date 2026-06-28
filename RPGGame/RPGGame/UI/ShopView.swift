import SwiftUI

struct ShopView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) var dismiss
    @State private var shopItems: [Equipment] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(shopItems) { item in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.displayName)
                                .foregroundColor(item.rarity.displayColor)
                            Text(item.statDescription)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        let price = item.level * 10
                        Button("购买 (\(price))") {
                            buy(item: item, price: price)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(gameState.player.gold < price)
                    }
                }
            }
            .navigationTitle("商店")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("刷新") { refresh() }
                }
            }
            .onAppear { refresh() }
        }
    }

    private func buy(item: Equipment, price: Int) {
        guard gameState.player.gold >= price else { return }
        gameState.player.gold -= price
        gameState.player.inventory.append(item)
        gameState.addMessage("购买 \(item.displayName)", type: .loot)
        if let index = shopItems.firstIndex(where: { $0.id == item.id }) {
            shopItems.remove(at: index)
        }
    }

    private func refresh() {
        shopItems = (0..<6).map { _ in EquipmentGenerator.generate(level: gameState.player.level) }
    }
}
