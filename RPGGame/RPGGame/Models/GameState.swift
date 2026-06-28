import Foundation
import Combine
import CoreGraphics

struct GameMessage: Identifiable {
    let id = UUID()
    let text: String
    let type: MessageType
    let timestamp: Date

    enum MessageType {
        case normal, warning, damage, heal, loot, death
    }
}

class GameState: ObservableObject {
    @Published var player: Player
    @Published var monsters: [Monster] = []
    @Published var currentMapLevel: Int = 1
    @Published var messages: [GameMessage] = []
    @Published var isPaused: Bool = false
    @Published var selectedMonster: Monster?
    @Published var mapObstacles: [CGRect] = []
    @Published var mapRivers: [CGRect] = []
    @Published var mapSize: CGSize = .zero
    @Published var skillCooldowns: [String: SkillCooldownState] = [:]
    @Published var gameTime: Double = 0

    private var cancellables = Set<AnyCancellable>()

    init(player: Player = Player()) {
        self.player = player
        updateSkills()
        setupAutoSave()

        player.$equipped
            .sink { [weak self] _ in
                self?.updateSkills()
            }
            .store(in: &cancellables)
    }

    private func setupAutoSave() {
        SaveSystem.setupAutoSave(for: self)
            .store(in: &cancellables)
    }

    /// 根据当前武器五行更新技能列表
    func updateSkills() {
        let skills = Skill.skillSet(for: player.attackElement)
        for skill in skills {
            if skillCooldowns[skill.id] == nil {
                skillCooldowns[skill.id] = SkillCooldownState()
            }
        }
    }

    /// 当前可用的4个技能
    var currentSkills: [Skill] {
        Skill.skillSet(for: player.attackElement)
    }

    func addMessage(_ text: String, type: GameMessage.MessageType = .normal) {
        messages.append(GameMessage(text: text, type: type, timestamp: Date()))
        if messages.count > 50 {
            messages.removeFirst(messages.count - 50)
        }
    }
}
