import Foundation
import Combine

/// 本地存档系统：支持多角色存档的增删改查
enum SaveSystem {
    private static let saveKey = "RPGGameSaveData_v2"
    private static let maxSaveSlots = 5

    /// 读取所有存档
    static func listSaves() -> [SaveData] {
        guard let data = UserDefaults.standard.data(forKey: saveKey) else { return [] }
        do {
            return try JSONDecoder().decode([SaveData].self, from: data)
        } catch {
            print("[SaveSystem] 读取存档列表失败: \(error)")
            return []
        }
    }

    /// 是否有任何存档
    static var hasSaves: Bool {
        !listSaves().isEmpty
    }

    /// 保存单个角色（新增或更新）
    @discardableResult
    static func save(_ data: SaveData) -> Bool {
        var saves = listSaves()
        if let index = saves.firstIndex(where: { $0.id == data.id }) {
            saves[index] = data
        } else if saves.count < maxSaveSlots {
            saves.append(data)
        } else {
            print("[SaveSystem] 存档槽位已满，无法创建新角色")
            return false
        }
        return saveAll(saves)
    }

    /// 删除指定存档
    static func delete(id: UUID) {
        var saves = listSaves()
        saves.removeAll { $0.id == id }
        saveAll(saves)
    }

    /// 根据 ID 读取存档
    static func load(id: UUID) -> SaveData? {
        listSaves().first { $0.id == id }
    }

    /// 创建新角色存档
    @discardableResult
    static func createNew(_ player: Player) -> Bool {
        save(player.saveData)
    }

    /// 清空所有存档
    static func deleteAll() {
        UserDefaults.standard.removeObject(forKey: saveKey)
    }

    /// 保存当前游戏状态并更新时间
    static func saveGame(_ gameState: GameState) {
        gameState.player.lastPlayTime = Date()
        save(gameState.player.saveData)
    }

    @discardableResult
    private static func saveAll(_ saves: [SaveData]) -> Bool {
        do {
            let encoded = try JSONEncoder().encode(saves)
            UserDefaults.standard.set(encoded, forKey: saveKey)
            print("[SaveSystem] 已保存 \(saves.count) 个角色存档")
            return true
        } catch {
            print("[SaveSystem] 保存失败: \(error)")
            return false
        }
    }

    /// 为 GameState 设置自动保存：玩家属性变化后 0.5 秒自动存档
    @discardableResult
    static func setupAutoSave(for gameState: GameState) -> AnyCancellable {
        gameState.player.objectWillChange
            .debounce(for: .seconds(0.5), scheduler: RunLoop.main)
            .sink { _ in
                save(gameState.player.saveData)
            }
    }
}
