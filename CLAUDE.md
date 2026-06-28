# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目结构说明

当前仓库存在两层结构，需要特别注意：

- **顶层** `/Users/yangzhuo/RPGGame_iOS/` 包含 `Package.swift`、`RPGGame.xcodeproj` 以及 `create_xcode_project.sh`、`fix_project.sh` 脚本。
- **实际可构建的 Xcode 工程** 位于 `/Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGame.xcodeproj`。
- 顶层 `Package.swift` 配置的 `path: "Sources"` 和 `Tests` 目录目前不存在，因此 `swift build` 在顶层会失败。
- 顶层 `RPGGame.xcodeproj` 引用的也是 `RPGGame/Sources/...` 路径下的文件，这些文件同样不存在，因此顶层工程目前无法直接构建。
- 当前真正可编译运行的 SwiftUI 代码位于 `RPGGame/RPGGame/` 下：
  - `RPGGameApp.swift` — 应用入口
  - `ContentView.swift` — 主视图
  - `Assets.xcassets` — 资源文件

## 常用命令

### 构建项目

实际可构建的工程在 `RPGGame/RPGGame.xcodeproj`，构建前需先进入该目录或指定工程路径：

```bash
cd /Users/yangzhuo/RPGGame_iOS/RPGGame
xcodebuild -project RPGGame.xcodeproj -scheme RPGGame -destination 'platform=iOS Simulator,name=iPhone 17' build
```

可用模拟器列表可通过以下命令查看：

```bash
xcodebuild -project RPGGame.xcodeproj -scheme RPGGame -destination 'platform=iOS Simulator' build
```

### 在 Xcode 中打开

```bash
open /Users/yangzhuo/RPGGame_iOS/RPGGame/RPGGame.xcodeproj
```

### 测试

当前项目没有测试目标，也没有 `Tests` 目录。如需添加测试，应在 `RPGGame/` 目录内创建 Xcode Unit/UI Test Target，或在整理好 SPM 目录结构后通过 `swift test` 运行。

### 代码检查 / Lint

仓库当前没有配置 `swiftlint`、SwiftFormat 或其他 lint 工具。`swiftlint` 在环境中未安装。

## 脚本说明

- `create_xcode_project.sh`：仅创建目录结构模板，不生成可编译工程。
- `fix_project.sh`：会删除当前目录下的 `RPGGame.xcodeproj` 并重新生成一个引用 `RPGGame/Sources/...` 路径的 project.pbxproj。当前这些源文件不存在，因此运行后仍需手动调整文件路径或目录结构。

## 代码架构

当前项目是一个标准的 SwiftUI iOS 应用模板，尚未引入复杂的业务架构：

- `RPGGameApp` 作为 `@main` 入口，使用 `WindowGroup` 承载 `ContentView`。
- `ContentView` 是唯一的视图，目前仅展示 "Hello, world!" 占位内容。
- 没有使用 SwiftData、Core Data、Combine 或第三方依赖。
- 没有分层架构（如 MVVM、Clean Architecture 等），后续扩展时可按 `Sources/App`、`Sources/Models`、`Sources/Scenes`、`Sources/Systems`、`Sources/UI`、`Sources/Utils` 目录组织。

## 游戏设计文档

## 核心玩法

- **类型**: 2D 俯视角开放世界 RPG
- **核心循环**: 探索 → 打怪 → 升级 → 爆装备 → 变强 → 挑战更强怪物

## 游戏系统

| 系统 | 说明 | 文档 |
|------|------|------|
| 装备系统 | 7槽位、5稀有度、五行属性、40+形容词 | [EQUIPMENT_SYSTEM.md](./docs/EQUIPMENT_SYSTEM.md) |
| 战斗系统 | 实时碰撞、五行相克、连招、装备可视化 | [COMBAT_SYSTEM.md](./docs/COMBAT_SYSTEM.md) |
| 怪物系统 | 7种怪物、AI状态机、掉落生成 | MONSTER_SYSTEM.md (待创建) |
| 升级系统 | 经验值、属性成长、技能点 | LEVELING_SYSTEM.md (待创建) |
| 存档系统 | 本地保存、自动/手动存档 | SAVE_SYSTEM.md (待创建) |

## 装备系统核心要点

- **7个装备槽位**: 头饰、项链、武器、衣服、裤子、鞋子、戒指
- **5级稀有度**: 白(普通)、绿(优秀)、蓝(稀有)、金(史诗)、红(传说)
- **五行属性**: 金(攻击)、木(生命)、水(魔法)、火(爆发)、土(防御)，相生相克
- **形容词前缀**: 40+个，影响装备属性（品质类、元素类、战斗类、特殊类、趣味类）
- **装备命名**: `[形容词] [五行] [装备名]`，如"完美的 火 龙鳞甲"

## 代码架构规划

```
RPGGame/
├── App/
│   └── RPGGameApp.swift          # @main 入口
├── Models/
│   ├── Player.swift              # 玩家数据（属性、装备、背包）
│   ├── Monster.swift             # 怪物数据（类型、属性、掉落）
│   ├── Equipment.swift           # 装备数据（槽位、稀有度、五行、形容词）
│   └── GameState.swift           # 全局状态管理
├── Scenes/
│   └── GameScene.swift           # SpriteKit 主场景（地图、渲染、输入）
├── Systems/
│   ├── CombatSystem.swift        # 战斗逻辑（伤害计算、五行相克）
│   ├── MonsterAI.swift           # 怪物AI（巡逻、追击、攻击）
│   ├── InventorySystem.swift     # 背包管理（添加、删除、整理）
│   ├── EquipmentSystem.swift     # 装备管理（穿戴、卸下、强化）
│   └── SaveSystem.swift          # 存档系统（保存、读取、删除）
├── UI/
│   ├── HUDView.swift             # 游戏HUD（血条、经验、金币）
│   ├── InventoryView.swift       # 背包界面（格子、拖拽、整理）
│   ├── StatusView.swift          # 状态面板（属性、装备、技能）
│   └── ShopView.swift            # 商店界面（买卖、刷新）
└── Utils/
    ├── Constants.swift           # 游戏常量（数值、配置）
    └── Extensions.swift          # 扩展方法
```

## 开发注意事项

- **修改代码时请以 `RPGGame/RPGGame/` 下的实际工程为准**
- **新增文件时按上述目录结构组织，保持代码清晰**
- **装备系统实现请参考 `docs/EQUIPMENT_SYSTEM.md` 的详细设计**
- **使用 SwiftUI 做UI覆盖层，SpriteKit 做游戏场景**
- **没有使用 SwiftData、Core Data、Combine 或第三方依赖**
- **部署目标**: iOS 26.5，支持 iPhone/iPad 模拟器
