import SwiftUI

struct InventoryView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) var dismiss
    @State private var selectedItem: Equipment?
    @State private var selectedSlot: EquipmentSlot?
    @State private var isSellMode = false
    @State private var selectedItemIDs: Set<UUID> = []
    @State private var showSellConfirm = false

    var body: some View {
        NavigationStack {
            inventoryContent
        }
    }

    private var inventoryContent: some View {
        ZStack(alignment: .bottom) {
            inventoryList
            if isSellMode {
                sellToolbar
            }
        }
        .sheet(item: $selectedItem) { item in
            EquipmentDetailSheet(item: item, gameState: gameState)
        }
        .sheet(item: $selectedSlot) { slot in
            if let item = gameState.player.equipped[slot] {
                EquipmentDetailView(item: item) {
                    gameState.player.unequip(slot: slot)
                }
            } else {
                EmptySlotView(slot: slot)
            }
        }
        .alert("确认卖出", isPresented: $showSellConfirm) {
            Button("取消", role: .cancel) { }
            Button("卖出 \(selectedItemIDs.count) 件", role: .destructive) {
                sellSelectedItems()
            }
        } message: {
            Text("将获得 \(totalSellPrice) 金币，此操作不可恢复。")
        }
    }

    private var inventoryList: some View {
        List {
            Section {
                CharacterEquipmentView(equipped: gameState.player.equipped) { slot in
                    selectedSlot = slot
                }
                .frame(height: 340)
                .listRowInsets(EdgeInsets())
            } header: {
                Text("当前装备")
            }

            Section {
                ForEach(gameState.player.inventory) { item in
                    InventoryItemRow(
                        item: item,
                        onEquip: {
                            gameState.player.equip(item)
                        },
                        onTap: {
                            if isSellMode {
                                toggleSelection(for: item)
                            } else {
                                selectedItem = item
                            }
                        },
                        isSelected: selectedItemIDs.contains(item.id),
                        isSellMode: isSellMode,
                        onToggle: {
                            toggleSelection(for: item)
                        }
                    )
                }
                .onDelete(perform: deleteItemsIfAllowed)
            } header: {
                HStack {
                    Text("背包物品")
                    Spacer()
                    if !gameState.player.inventory.isEmpty {
                        Text("\(gameState.player.inventory.count) 件")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("背包")
        .navigationBarItems(
            leading: leadingBarItem,
            trailing: trailingBarItems
        )
    }

    private var leadingBarItem: AnyView {
        if isSellMode {
            return AnyView(
                Button("完成") {
                    isSellMode = false
                    selectedItemIDs.removeAll()
                }
            )
        }
        return AnyView(EmptyView())
    }

    private var trailingBarItems: AnyView {
        if isSellMode {
            return AnyView(
                Button("全选") {
                    selectedItemIDs = Set(gameState.player.inventory.map(\.id))
                }
                .disabled(gameState.player.inventory.isEmpty)
            )
        }
        return AnyView(
            HStack {
                Button {
                    isSellMode = true
                    selectedItemIDs.removeAll()
                } label: {
                    Text("卖出")
                }
                Button("关闭") { dismiss() }
            }
        )
    }

    private var totalSellPrice: Int {
        gameState.player.inventory
            .filter { selectedItemIDs.contains($0.id) }
            .reduce(0) { $0 + $1.sellPrice }
    }

    private var sellToolbar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("已选 \(selectedItemIDs.count) 件")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("总计 \(totalSellPrice) 金币")
                        .font(.headline)
                        .foregroundColor(.orange)
                }

                Spacer()

                Button {
                    showSellConfirm = true
                } label: {
                    Text("卖出")
                        .font(.headline.bold())
                        .foregroundColor(.white)
                        .frame(width: 100, height: 44)
                        .background(selectedItemIDs.isEmpty ? Color.gray : Color.orange)
                        .cornerRadius(10)
                }
                .disabled(selectedItemIDs.isEmpty)
                .buttonStyle(.plain)
            }
            .padding()
            .background(.ultraThinMaterial)
        }
    }

    private func toggleSelection(for item: Equipment) {
        if selectedItemIDs.contains(item.id) {
            selectedItemIDs.remove(item.id)
        } else {
            selectedItemIDs.insert(item.id)
        }
    }

    private func sellSelectedItems() {
        let itemsToSell = gameState.player.inventory.filter { selectedItemIDs.contains($0.id) }
        let total = itemsToSell.reduce(0) { $0 + $1.sellPrice }
        gameState.player.gold += total
        gameState.player.inventory.removeAll { selectedItemIDs.contains($0.id) }
        gameState.addMessage("卖出 \(itemsToSell.count) 件装备，获得 \(total) 金币", type: .loot)
        selectedItemIDs.removeAll()
        isSellMode = false
    }

    private func deleteItemsIfAllowed(at offsets: IndexSet) {
        guard !isSellMode else { return }
        gameState.player.inventory.remove(atOffsets: offsets)
    }

    private func deleteItems(at offsets: IndexSet) {
        gameState.player.inventory.remove(atOffsets: offsets)
    }
}

/// 详情页 sheet：支持在详情中直接装备或卖出
struct EquipmentDetailSheet: View {
    let item: Equipment
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) var dismiss
    @State private var showSellConfirm = false

    var body: some View {
        NavigationStack {
            EquipmentDetailView(item: item)
                .navigationTitle("装备详情")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("关闭") { dismiss() }
                    }
                }
                .safeAreaInset(edge: .bottom) {
                    HStack(spacing: 12) {
                        Button {
                            gameState.player.equip(item)
                            dismiss()
                        } label: {
                            Text("装备")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                        }
                        .buttonStyle(.plain)

                        Button {
                            showSellConfirm = true
                        } label: {
                            Text("卖出 \(item.sellPrice)")
                                .font(.headline.bold())
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(12)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding()
                }
                .alert("确认卖出", isPresented: $showSellConfirm) {
                    Button("取消", role: .cancel) { }
                    Button("确认卖出", role: .destructive) {
                        sellItem()
                    }
                } message: {
                    Text("卖出后将获得 \(item.sellPrice) 金币，此操作不可恢复。")
                }
        }
    }

    private func sellItem() {
        guard let index = gameState.player.inventory.firstIndex(where: { $0.id == item.id }) else { return }
        let price = gameState.player.inventory[index].sellPrice
        gameState.player.gold += price
        gameState.player.inventory.remove(at: index)
        gameState.addMessage("卖出 \(item.displayName)，获得 \(price) 金币", type: .loot)
        dismiss()
    }
}

/// 人体装备面板：用简单人体轮廓展示 7 个装备槽位
struct CharacterEquipmentView: View {
    let equipped: [EquipmentSlot: Equipment]
    let onSlotTap: (EquipmentSlot) -> Void

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            let centerX = width / 2
            let centerY = height / 2
            let scale = min(width, height) / 280

            ZStack {
                // 背景
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray6))

                // 人体轮廓
                CharacterBodyShape(scale: scale)
                    .fill(Color(red: 1.0, green: 0.85, blue: 0.7))
                    .position(x: centerX, y: centerY)

                // 槽位按钮
                slotButton(.helmet, x: centerX, y: centerY - 110 * scale, scale: scale)
                slotButton(.necklace, x: centerX, y: centerY - 60 * scale, scale: scale)
                slotButton(.armor, x: centerX, y: centerY - 5 * scale, scale: scale)
                slotButton(.weapon, x: centerX + 75 * scale, y: centerY - 10 * scale, scale: scale)
                slotButton(.pants, x: centerX, y: centerY + 55 * scale, scale: scale)
                slotButton(.ring, x: centerX - 75 * scale, y: centerY + 20 * scale, scale: scale)
                slotButton(.boots, x: centerX, y: centerY + 115 * scale, scale: scale)
            }
        }
    }

    private func slotButton(_ slot: EquipmentSlot, x: CGFloat, y: CGFloat, scale: CGFloat) -> some View {
        Button {
            onSlotTap(slot)
        } label: {
            ZStack {
                Circle()
                    .fill(backgroundColor(for: slot))
                    .frame(width: 44 * scale, height: 44 * scale)
                    .overlay(
                        Circle()
                            .stroke(equipped[slot]?.rarity.displayColor ?? Color.gray.opacity(0.5), lineWidth: 2)
                    )

                if equipped[slot] != nil {
                    Text(slotIcon(for: slot))
                        .font(.system(size: 18 * scale))
                } else {
                    Text(slot.rawValue)
                        .font(.system(size: 10 * scale))
                        .foregroundColor(.secondary)
                }
            }
        }
        .position(x: x, y: y)
        .buttonStyle(.plain)
    }

    private func backgroundColor(for slot: EquipmentSlot) -> Color {
        if let item = equipped[slot] {
            return item.element.displayColor.opacity(0.15)
        }
        return Color(.systemBackground)
    }

    private func slotIcon(for slot: EquipmentSlot) -> String {
        switch slot {
        case .helmet: return "🪖"
        case .necklace: return "📿"
        case .weapon: return "⚔️"
        case .armor: return "🛡️"
        case .pants: return "👖"
        case .boots: return "👢"
        case .ring: return "💍"
        }
    }
}

/// 简单人体轮廓形状
struct CharacterBodyShape: Shape {
    let scale: CGFloat

    func path(in rect: CGRect) -> Path {
        let centerX = rect.midX
        let centerY = rect.midY
        let s = scale

        var path = Path()

        // 头
        path.addEllipse(in: CGRect(x: centerX - 20 * s, y: centerY - 110 * s, width: 40 * s, height: 40 * s))

        // 身体
        path.addRoundedRect(in: CGRect(x: centerX - 25 * s, y: centerY - 60 * s, width: 50 * s, height: 70 * s),
                            cornerSize: CGSize(width: 8 * s, height: 8 * s))

        // 左臂
        path.addRoundedRect(in: CGRect(x: centerX - 45 * s, y: centerY - 55 * s, width: 15 * s, height: 55 * s),
                            cornerSize: CGSize(width: 6 * s, height: 6 * s))

        // 右臂
        path.addRoundedRect(in: CGRect(x: centerX + 30 * s, y: centerY - 55 * s, width: 15 * s, height: 55 * s),
                            cornerSize: CGSize(width: 6 * s, height: 6 * s))

        // 左腿
        path.addRoundedRect(in: CGRect(x: centerX - 22 * s, y: centerY + 5 * s, width: 18 * s, height: 65 * s),
                            cornerSize: CGSize(width: 6 * s, height: 6 * s))

        // 右腿
        path.addRoundedRect(in: CGRect(x: centerX + 4 * s, y: centerY + 5 * s, width: 18 * s, height: 65 * s),
                            cornerSize: CGSize(width: 6 * s, height: 6 * s))

        return path
    }
}

/// 空槽位提示
struct EmptySlotView: View {
    let slot: EquipmentSlot
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text(slot.rawValue)
                    .font(.largeTitle)
                Text("当前未装备")
                    .foregroundColor(.secondary)
                Spacer()
            }
            .padding()
            .navigationTitle("装备槽位")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

struct InventoryItemRow: View {
    let item: Equipment
    let onEquip: () -> Void
    let onTap: () -> Void
    var isSelected: Bool = false
    var isSellMode: Bool = false
    var onToggle: (() -> Void)?

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // 卖出模式下的选择框
                if isSellMode {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(isSelected ? .blue : .gray.opacity(0.5))
                        .font(.title3)
                        .frame(width: 28)
                }

                // 稀有度边框与五行色块
                ZStack {
                    Circle()
                        .fill(item.element.displayColor.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Text(item.element.rawValue)
                        .font(.caption)
                        .foregroundColor(item.element.displayColor)
                }
                .overlay(
                    Circle()
                        .stroke(item.rarity.displayColor, lineWidth: 2)
                )

                VStack(alignment: .leading, spacing: 4) {
                    Text(item.displayName)
                        .font(.headline)
                        .foregroundColor(item.rarity.textColor)
                        .lineLimit(1)

                    HStack(spacing: 8) {
                        Text(item.rarity.rawValue)
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(item.rarity.textColor.opacity(0.15))
                            .foregroundColor(item.rarity.textColor)
                            .cornerRadius(4)

                        Text(item.statDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }

                    if isSellMode {
                        Text("💰 \(item.sellPrice)")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }

                Spacer()

                if isSellMode {
                    Button {
                        onToggle?()
                    } label: {
                        Text(isSelected ? "已选" : "选择")
                            .font(.caption.bold())
                            .foregroundColor(isSelected ? .white : .blue)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(isSelected ? Color.blue : Color.blue.opacity(0.15))
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                } else {
                    Button("装备") {
                        onEquip()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
