import SwiftUI

/// 人物选择界面：列出所有存档角色，支持创建新角色、进入游戏、删除存档
struct CharacterSelectionView: View {
    @State private var saves: [SaveData] = []
    @State private var showCreation = false
    @State private var selectedSave: SaveData?
    @State private var saveToDelete: SaveData?
    @State private var isLoading = true

    let onPlay: (Player) -> Void

    var body: some View {
        NavigationStack {
            ZStack {
                if isLoading {
                    ProgressView("加载存档中...")
                } else {
                    content
                }
            }
            .navigationTitle("选择人物")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showCreation = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(saves.count >= 5)
                }
            }
            .sheet(isPresented: $showCreation) {
                CharacterCreationView { newPlayer in
                    SaveSystem.createNew(newPlayer)
                    showCreation = false
                    refreshSaves()
                    onPlay(newPlayer)
                }
            }
            .onAppear {
                refreshSaves()
            }
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            if saves.isEmpty {
                emptyView
            } else {
                saveList
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "person.crop.circle.badge.plus")
                .font(.system(size: 80))
                .foregroundColor(.blue.opacity(0.6))

            Text("还没有角色")
                .font(.title2.bold())

            Text("点击右上角 + 创建你的第一个英雄")
                .foregroundColor(.secondary)

            Spacer()
        }
    }

    private var saveList: some View {
        List {
            Section("已有角色 \(saves.count)/5") {
                ForEach(saves, id: \.id) { save in
                    SaveSlotRow(save: save) {
                        selectedSave = save
                        let player = Player(saveData: save)
                        onPlay(player)
                    } onDelete: {
                        saveToDelete = save
                    }
                }
            }

            Section {
                Button {
                    showCreation = true
                } label: {
                    Label("创建新角色", systemImage: "plus.circle")
                }
                .disabled(saves.count >= 5)
            }
        }
        .listStyle(.insetGrouped)
        .alert(item: $saveToDelete) { save in
            Alert(
                title: Text("删除角色"),
                message: Text("确定要删除「\(save.playerName)」吗？此操作不可恢复。"),
                primaryButton: .destructive(Text("删除")) {
                    SaveSystem.delete(id: save.id)
                    refreshSaves()
                },
                secondaryButton: .cancel()
            )
        }
    }

    private func refreshSaves() {
        DispatchQueue.global(qos: .userInitiated).async {
            let saves = SaveSystem.listSaves()
            DispatchQueue.main.async {
                self.saves = saves
                self.isLoading = false
            }
        }
    }
}

/// 单个存档槽位卡片
struct SaveSlotRow: View {
    let save: SaveData
    let onPlay: () -> Void
    let onDelete: () -> Void

    private var formattedPlayTime: String {
        let seconds = Int(save.totalPlayTime)
        if seconds < 60 {
            return "\(seconds)秒"
        } else if seconds < 3600 {
            return "\(seconds / 60)分钟"
        } else {
            return "\(seconds / 3600)小时\((seconds % 3600) / 60)分钟"
        }
    }

    private var lastPlayText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: save.lastPlayTime, relativeTo: Date())
    }

    var body: some View {
        Button(action: onPlay) {
            HStack(spacing: 16) {
                // 人物小头像
                CharacterPreview(
                    appearance: save.appearance,
                    size: 70
                )
                .frame(width: 70, height: 70)
                .background(
                    Circle()
                        .fill(save.characterTemplate.defaultAppearance.skinColor.uiColor == save.appearance.skinColor.uiColor
                              ? Color.gray.opacity(0.1)
                              : Color(uiColor: save.appearance.skinColor.uiColor).opacity(0.2))
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(save.playerName)
                            .font(.headline)
                            .foregroundColor(.primary)

                        Spacer()

                        Text("Lv.\(save.playerLevel)")
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.15))
                            .foregroundColor(.blue)
                            .cornerRadius(4)
                    }

                    HStack(spacing: 8) {
                        Text(save.characterTemplate.themeColor + " " + save.characterTemplate.rawValue)
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Text("💰 \(save.playerGold)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    HStack(spacing: 12) {
                        Text("⏱ \(formattedPlayTime)")
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        Text("🕐 \(lastPlayText)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray.opacity(0.5))
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
    }
}

extension SaveData: Identifiable {}
