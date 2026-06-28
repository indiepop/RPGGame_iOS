import SwiftUI

struct StatusView: View {
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) var dismiss
    @State private var selectedItem: Equipment?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    equipmentPanel
                    statsPanel
                }
                .padding()
            }
            .navigationTitle("状态")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .sheet(item: $selectedItem) { item in
                EquipmentDetailView(item: item)
            }
        }
    }

    private var equipmentPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("已装备")
                .font(.headline)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(EquipmentSlot.allCases) { slot in
                    EquipmentSlotCard(
                        slot: slot,
                        item: gameState.player.equipped[slot],
                        onTap: { item in
                            if let item = item {
                                selectedItem = item
                            }
                        }
                    )
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    private var statsPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("基础属性")
                .font(.headline)

            let stats = gameState.player.totalStats
            ForEach(StatType.allCases, id: \.self) { stat in
                HStack {
                    Text(stat.rawValue)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(Int(stats[stat, default: 0]))")
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct EquipmentSlotCard: View {
    let slot: EquipmentSlot
    let item: Equipment?
    let onTap: (Equipment?) -> Void

    var body: some View {
        Button {
            onTap(item)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(slot.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }

                if let item = item {
                    Text(item.displayName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(item.rarity.textColor)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(item.statDescription)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                } else {
                    Text("未装备")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(item?.rarity.displayColor ?? Color.gray.opacity(0.3), lineWidth: 2)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct EquipmentDetailView: View {
    let item: Equipment
    var onUnequip: (() -> Void)?
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("装备信息") {
                    HStack {
                        Text("名称")
                        Spacer()
                        Text(item.displayName)
                            .foregroundColor(item.rarity.displayColor)
                    }
                    HStack {
                        Text("稀有度")
                        Spacer()
                        Text(item.rarity.rawValue)
                            .foregroundColor(item.rarity.displayColor)
                    }
                    HStack {
                        Text("五行")
                        Spacer()
                        Text(item.element.rawValue)
                            .foregroundColor(item.element.displayColor)
                    }
                    HStack {
                        Text("等级")
                        Spacer()
                        Text("\(item.level)")
                    }
                }

                Section("属性") {
                    ForEach(item.finalStats.sorted { $0.key.rawValue < $1.key.rawValue }, id: \.key) { stat, value in
                        HStack {
                            Text(stat.rawValue)
                            Spacer()
                            Text("\(Int(value))")
                        }
                    }
                }

                if !item.adjectives.isEmpty {
                    Section("词缀") {
                        ForEach(item.adjectives) { adj in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(adj.displayName)
                                    .fontWeight(.semibold)
                                if let desc = adj.specialDescription {
                                    Text(desc)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }

                if let onUnequip = onUnequip {
                    Section {
                        Button(role: .destructive) {
                            onUnequip()
                            dismiss()
                        } label: {
                            HStack {
                                Spacer()
                                Text("卸下装备")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                }
            }
            .navigationTitle("装备详情")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}
