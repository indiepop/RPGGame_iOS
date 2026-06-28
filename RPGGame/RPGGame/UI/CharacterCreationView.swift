import SwiftUI

/// 角色创建流程：取名 → 选择模板 → 进入游戏
struct CharacterCreationView: View {
    let onComplete: (Player) -> Void

    @State private var name: String = ""
    @State private var selectedTemplate: CharacterTemplate = .warrior
    @State private var currentStep: CreationStep = .name

    enum CreationStep {
        case name
        case template
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 进度指示器
                ProgressView(value: currentStep == .name ? 0.5 : 1.0)
                    .padding(.horizontal)
                    .padding(.top)

                if currentStep == .name {
                    NameInputStep(name: $name) {
                        withAnimation {
                            currentStep = .template
                        }
                    }
                } else {
                    TemplateSelectionStep(
                        name: name,
                        selectedTemplate: $selectedTemplate,
                        onBack: {
                            withAnimation {
                                currentStep = .name
                            }
                        },
                        onComplete: {
                            let player = Player(name: name, characterTemplate: selectedTemplate)
                            onComplete(player)
                        }
                    )
                }
            }
        }
    }
}

// MARK: - 取名步骤
struct NameInputStep: View {
    @Binding var name: String
    let onNext: () -> Void

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && name.count <= 12
    }

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            Text("踏上冒险之旅")
                .font(.largeTitle.bold())

            Text("给你的英雄取个名字")
                .font(.title3)
                .foregroundColor(.secondary)

            TextField("输入名字", text: $name)
                .textFieldStyle(.roundedBorder)
                .font(.title2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .onSubmit {
                    if isValid { onNext() }
                }

            if !isValid && !name.isEmpty {
                Text(name.count > 12 ? "名字不能超过 12 个字" : "名字不能为空")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Spacer()

            Button {
                onNext()
            } label: {
                Text("下一步")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isValid ? Color.blue : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!isValid)
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
    }
}

// MARK: - 模板选择步骤
struct TemplateSelectionStep: View {
    let name: String
    @Binding var selectedTemplate: CharacterTemplate
    let onBack: () -> Void
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("\(name)，选择你的出身")
                .font(.title2.bold())
                .padding(.top)

            Text("人物模板决定初始外观，游戏中可随时更换装备")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(CharacterTemplate.allCases) { template in
                    TemplateCard(
                        template: template,
                        isSelected: selectedTemplate == template
                    ) {
                        withAnimation(.spring()) {
                            selectedTemplate = template
                        }
                    }
                }
            }
            .padding()

            Spacer()

            HStack(spacing: 12) {
                Button {
                    onBack()
                } label: {
                    Text("返回")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(12)
                }

                Button {
                    onComplete()
                } label: {
                    Text("开始冒险")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 32)
        }
    }
}

// MARK: - 模板卡片
struct TemplateCard: View {
    let template: CharacterTemplate
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                // 简笔人物预览
                CharacterPreview(
                    appearance: template.defaultAppearance,
                    size: 80
                )
                .frame(height: 90)

                Text(template.themeColor + " " + template.rawValue)
                    .font(.headline)

                Text(template.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding()
            .frame(maxWidth: .infinity, minHeight: 180)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: isSelected ? 3 : 1)
                    )
                    .shadow(color: isSelected ? Color.blue.opacity(0.3) : Color.clear, radius: 8)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 简笔人物预览（用于 UI）
struct CharacterPreview: View {
    let appearance: CharacterAppearance
    let size: CGFloat

    var body: some View {
        let s = size
        ZStack {
            // 身体
            RoundedRectangle(cornerRadius: s * 0.15)
                .fill(Color(uiColor: appearance.skinColor.uiColor))
                .frame(width: s * 0.5, height: s * 0.6)
                .offset(y: s * 0.1)

            // 肌肉线条（仅健硕/魁梧）
            if appearance.muscleLevel == .muscular || appearance.muscleLevel == .bulky {
                Path { path in
                    let width = s * (appearance.muscleLevel == .bulky ? 0.55 : 0.5)
                    path.move(to: CGPoint(x: 0, y: -s * 0.05))
                    path.addLine(to: CGPoint(x: 0, y: s * 0.25))
                }
                .stroke(Color.black.opacity(0.2), lineWidth: 2)
                .frame(width: s, height: s)
            }

            // 头部
            Circle()
                .fill(Color(uiColor: appearance.skinColor.uiColor))
                .frame(width: s * 0.35, height: s * 0.35)
                .offset(y: -s * 0.25)

            // 头发
            Circle()
                .fill(Color(uiColor: appearance.hairColor.uiColor))
                .frame(width: s * 0.38, height: s * 0.38)
                .offset(y: -s * 0.3)
                .mask(
                    Circle()
                        .offset(y: -s * 0.04)
                        .frame(width: s * 0.38, height: s * 0.38)
                )

            // 眼睛
            HStack(spacing: s * 0.06) {
                Circle()
                    .fill(Color(uiColor: appearance.eyeColor.uiColor))
                    .frame(width: s * 0.06, height: s * 0.06)
                Circle()
                    .fill(Color(uiColor: appearance.eyeColor.uiColor))
                    .frame(width: s * 0.06, height: s * 0.06)
            }
            .offset(y: -s * 0.24)

            // 眉毛
            HStack(spacing: s * 0.06) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.black.opacity(0.6))
                    .frame(width: s * 0.08, height: s * 0.015)
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.black.opacity(0.6))
                    .frame(width: s * 0.08, height: s * 0.015)
            }
            .offset(y: -s * 0.28)

            // 嘴巴/表情
            expressionView
                .offset(y: -s * 0.18)

            // 手臂
            HStack(spacing: s * 0.35) {
                RoundedRectangle(cornerRadius: s * 0.05)
                    .fill(Color(uiColor: appearance.skinColor.uiColor))
                    .frame(width: s * 0.12, height: s * 0.45)
                RoundedRectangle(cornerRadius: s * 0.05)
                    .fill(Color(uiColor: appearance.skinColor.uiColor))
                    .frame(width: s * 0.12, height: s * 0.45)
            }
            .offset(y: s * 0.1)
        }
        .frame(width: s, height: s)
    }

    @ViewBuilder
    private var expressionView: some View {
        let s = size
        switch appearance.expression {
        case .smile:
            Path { path in
                path.addArc(center: CGPoint(x: 0, y: -s * 0.02),
                           radius: s * 0.05,
                           startAngle: .zero,
                           endAngle: .radians(.pi),
                           clockwise: false)
            }
            .stroke(Color.red.opacity(0.7), lineWidth: 2)
            .frame(width: s * 0.15, height: s * 0.08)
        case .angry:
            HStack(spacing: s * 0.02) {
                Rectangle().fill(Color.black).frame(width: s * 0.03, height: s * 0.01)
                Rectangle().fill(Color.black).frame(width: s * 0.03, height: s * 0.01)
            }
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.black)
                .frame(width: s * 0.06, height: s * 0.03)
                .offset(y: s * 0.02)
        case .serious, .determined:
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.black)
                .frame(width: s * 0.08, height: s * 0.02)
        case .neutral:
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.black.opacity(0.6))
                .frame(width: s * 0.07, height: s * 0.015)
        }
    }
}
