import SwiftUI

struct JoystickView: View {
    let onChange: (CGFloat, CGFloat) -> Void

    @State private var dragOffset: CGSize = .zero
    private let maxRadius: CGFloat = 50

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: maxRadius * 2, height: maxRadius * 2)
            Circle()
                .fill(Color.white.opacity(0.8))
                .frame(width: 50, height: 50)
                .offset(dragOffset)
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    let dx = value.translation.width
                    let dy = value.translation.height
                    let distance = hypot(dx, dy)
                    let scale = distance > 0 ? min(distance, maxRadius) / distance : 0
                    dragOffset = CGSize(width: dx * scale, height: dy * scale)
                    if distance > 0 {
                        // SwiftUI 的 y 轴向下为正，SpriteKit 向上为正，因此翻转 dy
                        onChange(dx / distance, -dy / distance)
                    }
                }
                .onEnded { _ in
                    dragOffset = .zero
                    onChange(0, 0)
                }
        )
    }
}
