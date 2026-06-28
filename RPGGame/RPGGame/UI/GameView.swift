import SwiftUI
import SpriteKit

struct GameView: View {
    @StateObject private var gameState: GameState
    @State private var scene: GameScene
    @State private var showInventory = false
    @State private var showStatus = false
    @State private var showShop = false
    @State private var showExitConfirm = false
    let onExit: () -> Void

    init(player: Player = Player(), onExit: @escaping () -> Void = {}) {
        let gameState = GameState(player: player)
        _gameState = StateObject(wrappedValue: gameState)
        self.onExit = onExit

        let newScene = GameScene(size: CGSize(width: GameConstants.mapSize, height: GameConstants.mapSize))
        newScene.gameState = gameState
        newScene.scaleMode = .aspectFill
        _scene = State(wrappedValue: newScene)
    }

    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()

            VStack {
                topBar
                Spacer()
                HStack(alignment: .center) {
                    JoystickView { dx, dy in
                        scene.setPlayerMovement(dx: dx, dy: dy)
                    }
                    Spacer()
                    actionButtons
                }
                .padding()
            }
        }
        .sheet(isPresented: $showInventory) {
            InventoryView(gameState: gameState)
        }
        .sheet(isPresented: $showStatus) {
            StatusView(gameState: gameState)
        }
        .sheet(isPresented: $showShop) {
            ShopView(gameState: gameState)
        }
        .alert("返回人物选择", isPresented: $showExitConfirm) {
            Button("取消", role: .cancel) { }
            Button("退出并保存", role: .destructive) {
                SaveSystem.save(gameState.player.saveData)
                onExit()
            }
        } message: {
            Text("当前游戏进度会自动保存。确定要返回人物选择界面吗？")
        }
    }

    private var topBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 8) {
                HUDView(gameState: gameState)
                MinimapView(gameState: gameState)
            }
            Spacer()
            controlButtons
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var controlButtons: some View {
        VStack(spacing: 8) {
            Button("背包") { showInventory = true }
                .buttonStyle(.borderedProminent)
            Button("状态") { showStatus = true }
                .buttonStyle(.borderedProminent)
            Button("商店") { showShop = true }
                .buttonStyle(.borderedProminent)
            Button("退出") { showExitConfirm = true }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
        }
        .frame(width: 70)
    }

    private var actionButtons: some View {
        let skills = gameState.currentSkills
        return ZStack {
            attackButton

            if skills.count >= 1 {
                skillButton(for: skills[0])
                    .offset(x: 0, y: -64)
            }
            if skills.count >= 2 {
                skillButton(for: skills[1])
                    .offset(x: -64, y: 0)
            }
            if skills.count >= 3 {
                skillButton(for: skills[2])
                    .offset(x: 64, y: 0)
            }
            if skills.count >= 4 {
                skillButton(for: skills[3])
                    .offset(x: 0, y: 64)
            }
        }
        .frame(width: 190, height: 190)
    }

    private func skillOffset(for index: Int) -> CGSize {
        // 0:上, 1:左, 2:右, 3:下
        switch index {
        case 0: return CGSize(width: 0, height: -64)
        case 1: return CGSize(width: -64, height: 0)
        case 2: return CGSize(width: 64, height: 0)
        case 3: return CGSize(width: 0, height: 64)
        default: return .zero
        }
    }

    private func skillButton(for skill: Skill) -> some View {
        SkillButton(skill: skill, gameState: gameState) {
            scene.performSkill(skill)
        }
    }

    private var attackButton: some View {
        Button {
            scene.performAttack()
        } label: {
            Text("攻")
                .font(.title.bold())
                .foregroundColor(.white)
                .frame(width: 70, height: 70)
                .background(
                    Circle()
                        .fill(Color.red.opacity(0.8))
                        .shadow(radius: 4)
                )
        }
    }
}

struct SkillButton: View {
    let skill: Skill
    @ObservedObject var gameState: GameState
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(skill.name)
                .font(.caption.bold())
                .foregroundColor(.white)
                .frame(width: 52, height: 52)
                .background(
                    Circle()
                        .fill(isReady ? Color.purple.opacity(0.9) : Color.gray.opacity(0.5))
                )
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                )
        }
        .disabled(!isReady)
    }

    private var isReady: Bool {
        let state = gameState.skillCooldowns[skill.id] ?? SkillCooldownState()
        return state.isReady(currentTime: gameState.gameTime, cooldown: skill.cooldown)
    }
}
