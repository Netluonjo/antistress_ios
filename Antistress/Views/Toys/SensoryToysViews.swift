import SwiftUI
import QuartzCore

// MARK: - 1. Bubble Wrap
struct BubbleWrapToyView: View {
    let rows = 9
    let cols = 6
    @State private var popped: Set<Int> = []

    var body: some View {
        VStack(spacing: 16) {
            Text("Đã bóp nổ: \(popped.count) / \(rows * cols) bong bóng")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: cols), spacing: 10) {
                ForEach(0..<(rows * cols), id: \.self) { idx in
                    let isPopped = popped.contains(idx)
                    ZStack {
                        Circle()
                            .fill(
                                isPopped
                                ? RadialGradient(colors: [Color.white.opacity(0.08), Color.white.opacity(0.18)], center: .center, startRadius: 2, endRadius: 26)
                                : RadialGradient(colors: [Color(hex: "#E0F7FA"), Color(hex: "#00B4D8").opacity(0.75)], center: .topLeading, startRadius: 4, endRadius: 28)
                            )
                            .overlay(
                                Circle().stroke(Color.white.opacity(isPopped ? 0.15 : 0.65), lineWidth: 1.5)
                            )
                            .shadow(color: Color.black.opacity(isPopped ? 0.05 : 0.25), radius: isPopped ? 1 : 4, y: isPopped ? 0 : 3)

                        if !isPopped {
                            Circle()
                                .fill(Color.white.opacity(0.75))
                                .frame(width: 10, height: 10)
                                .offset(x: -9, y: -9)
                        } else {
                            Image(systemName: "sparkle")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.25))
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .scaleEffect(isPopped ? 0.88 : 1.0)
                    .animation(.spring(response: 0.22, dampingFraction: 0.6), value: isPopped)
                    .onTapGesture {
                        if !isPopped {
                            popped.insert(idx)
                            AudioHapticEngine.shared.playBubblePop()
                        }
                    }
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.08)))

            Button {
                AudioHapticEngine.shared.playSparkle()
                withAnimation(.spring()) { popped.removeAll() }
            } label: {
                Label("Làm mới tấm xốp", systemImage: "arrow.clockwise")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color(hex: "#00B4D8")))
            }
        }
        .padding()
    }
}

// MARK: - 2. Pop-It Rainbow Board
struct PopItToyView: View {
    let rowColors: [Color] = [
        Color(hex: "#FF4365"), Color(hex: "#FF9F1C"), Color(hex: "#FFD166"),
        Color(hex: "#06D6A0"), Color(hex: "#118AB2"), Color(hex: "#8338EC")
    ]
    @State private var pushed: Set<Int> = []
    @State private var isFlipped = false

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 10) {
                ForEach(0..<6, id: \.self) { r in
                    HStack(spacing: 10) {
                        ForEach(0..<6, id: \.self) { c in
                            let idx = r * 6 + c
                            let isDown = pushed.contains(idx)
                            let baseColor = rowColors[r]
                            ZStack {
                                Circle()
                                    .fill(isDown ? baseColor.opacity(0.45) : baseColor)
                                    .overlay(
                                        Circle()
                                            .stroke(isDown ? Color.black.opacity(0.35) : Color.white.opacity(0.55), lineWidth: 3)
                                    )
                                    .shadow(color: Color.black.opacity(isDown ? 0.05 : 0.35), radius: isDown ? 1 : 5, y: isDown ? 0 : 4)
                                if !isDown {
                                    Circle()
                                        .fill(Color.white.opacity(0.35))
                                        .frame(width: 12, height: 12)
                                        .offset(x: -8, y: -8)
                                }
                            }
                            .frame(width: 46, height: 46)
                            .scaleEffect(isDown ? 0.88 : 1.0)
                            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isDown)
                            .onTapGesture {
                                if isDown {
                                    pushed.remove(idx)
                                    AudioHapticEngine.shared.playPopIt(pushed: false)
                                } else {
                                    pushed.insert(idx)
                                    AudioHapticEngine.shared.playPopIt(pushed: true)
                                }
                            }
                        }
                    }
                }
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 32)
                    .fill(Color(hex: "#1E293B"))
                    .overlay(RoundedRectangle(cornerRadius: 32).stroke(Color.white.opacity(0.18), lineWidth: 2))
            )
            .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))

            Button {
                AudioHapticEngine.shared.playSwitchClick(isOn: true)
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    isFlipped.toggle()
                    pushed.removeAll()
                }
            } label: {
                Label("Lật ngược bảng Pop-it", systemImage: "arrow.triangle.2.circlepath")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color(hex: "#FF4365")))
            }
        }
        .padding()
    }
}

// MARK: - 3. Switches & Arcade Buttons
struct SwitchesToyView: View {
    @State private var toggles = [false, true, false, true]
    @State private var arcadePressed = [false, false, false]
    @State private var sliderVal: Double = 0.5
    @State private var clickCount = 0

    var body: some View {
        VStack(spacing: 24) {
            Text("Số lần bấm: \(clickCount)")
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: "#EAB308"))

            // Metallic Toggle Switches
            HStack(spacing: 18) {
                ForEach(0..<4, id: \.self) { i in
                    VStack(spacing: 10) {
                        Circle()
                            .fill(toggles[i] ? Color(hex: "#22C55E") : Color.gray.opacity(0.3))
                            .frame(width: 12, height: 12)
                            .shadow(color: toggles[i] ? Color(hex: "#22C55E") : .clear, radius: 6)

                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: "#334155"))
                                .frame(width: 54, height: 96)
                                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.2), lineWidth: 2))

                            RoundedRectangle(cornerRadius: 12)
                                .fill(toggles[i] ? Color(hex: "#EAB308") : Color(hex: "#94A3B8"))
                                .frame(width: 42, height: 42)
                                .offset(y: toggles[i] ? -20 : 20)
                                .shadow(radius: 4)
                        }
                        .onTapGesture {
                            withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                                toggles[i].toggle()
                            }
                            clickCount += 1
                            AudioHapticEngine.shared.playSwitchClick(isOn: toggles[i])
                        }
                    }
                }
            }
            .padding(20)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color.white.opacity(0.08)))

            // Arcade Push Buttons
            HStack(spacing: 24) {
                let colors: [Color] = [Color(hex: "#EF4444"), Color(hex: "#3B82F6"), Color(hex: "#22C55E")]
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(colors[i])
                        .frame(width: 72, height: 72)
                        .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 4))
                        .shadow(color: colors[i].opacity(0.5), radius: arcadePressed[i] ? 2 : 10, y: arcadePressed[i] ? 1 : 6)
                        .scaleEffect(arcadePressed[i] ? 0.9 : 1.0)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in
                                    if !arcadePressed[i] {
                                        arcadePressed[i] = true
                                        clickCount += 1
                                        AudioHapticEngine.shared.playSwitchClick(isOn: true)
                                    }
                                }
                                .onEnded { _ in
                                    arcadePressed[i] = false
                                    AudioHapticEngine.shared.playSwitchClick(isOn: false)
                                }
                        )
                }
            }

            // Smooth Dimmer Slider
            VStack(spacing: 8) {
                Text("Thanh gạt mượt mà: \(Int(sliderVal * 100))%")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.white.opacity(0.75))
                Slider(value: $sliderVal, in: 0...1)
                    .tint(Color(hex: "#EAB308"))
                    .onChange(of: Int(sliderVal * 10)) { _ in
                        AudioHapticEngine.shared.haptic(.light)
                    }
            }
            .padding(.horizontal, 28)
        }
        .padding()
    }
}

// MARK: - 4. Squishy Slime (24-node soft-body physics matching Android SlimeSquishView)
final class SlimePhysicsModel: ObservableObject {
    let numNodes = 24
    var nodeAngles: [CGFloat] = []
    var nodeRadii: [CGFloat] = []
    var nodeVelocities: [CGFloat] = []
    var baseRadius: CGFloat = 120
    @Published var tick: UInt64 = 0

    private var lastSquishSoundTime: TimeInterval = 0

    init() {
        for i in 0..<numNodes {
            nodeAngles.append((2 * .pi / CGFloat(numNodes)) * CGFloat(i))
            nodeRadii.append(baseRadius)
            nodeVelocities.append(0)
        }
    }

    func updateBounds(width: CGFloat) {
        let target = min(width * 0.32, 140)
        guard abs(target - baseRadius) > 1 else { return }
        let ratio = target / max(baseRadius, 1)
        baseRadius = target
        for i in 0..<numNodes {
            nodeRadii[i] *= ratio
        }
    }

    func step() {
        let stiffness: CGFloat = 32
        let damping: CGFloat = 0.88
        let neighborCoupling: CGFloat = 14
        var isMoving = false

        for i in 0..<numNodes {
            let displacement = nodeRadii[i] - baseRadius
            let force = -stiffness * displacement
            let prev = (i - 1 + numNodes) % numNodes
            let next = (i + 1) % numNodes
            let neighborPull = ((nodeRadii[prev] + nodeRadii[next]) / 2 - nodeRadii[i]) * neighborCoupling

            nodeVelocities[i] += (force + neighborPull) * 0.016
            nodeVelocities[i] *= damping
            nodeRadii[i] += nodeVelocities[i]

            if abs(nodeVelocities[i]) > 0.03 || abs(displacement) > 0.3 {
                isMoving = true
            }
        }
        if isMoving {
            tick &+= 1
        }
    }

    func deform(at location: CGPoint, center: CGPoint) {
        let dx = location.x - center.x
        let dy = location.y - center.y
        let distToCenter = hypot(dx, dy)
        let touchAngle = atan2(dy, dx)

        for i in 0..<numNodes {
            var diff = touchAngle - nodeAngles[i]
            while diff > .pi { diff -= 2 * .pi }
            while diff < -.pi { diff += 2 * .pi }

            let angleDist = abs(diff)
            if angleDist < .pi / 3 {
                let factor = 1 - angleDist / (.pi / 3)
                let targetRadius = min(max(distToCenter, baseRadius * 0.4), baseRadius * 1.8)
                nodeRadii[i] += (targetRadius - nodeRadii[i]) * factor * 0.45
            }
        }

        let now = CACurrentMediaTime()
        if now - lastSquishSoundTime > 0.11 {
            lastSquishSoundTime = now
            AudioHapticEngine.shared.playSlimeSquish(pitch: 0.9 + Double(distToCenter / 220))
        }
        tick &+= 1
    }

    func reset() {
        for i in 0..<numNodes {
            nodeRadii[i] = baseRadius
            nodeVelocities[i] = 0
        }
        AudioHapticEngine.shared.playSlimeSquish(pitch: 1.0)
        tick &+= 1
    }

    func slimePath(cx: CGFloat, cy: CGFloat, scale: CGFloat) -> Path {
        var pts: [CGPoint] = []
        pts.reserveCapacity(numNodes)
        for i in 0..<numNodes {
            let r = nodeRadii[i] * scale
            let a = nodeAngles[i]
            pts.append(CGPoint(x: cx + r * cos(a), y: cy + r * sin(a)))
        }
        var path = Path()
        let firstMid = CGPoint(x: (pts[0].x + pts[numNodes - 1].x) / 2, y: (pts[0].y + pts[numNodes - 1].y) / 2)
        path.move(to: firstMid)
        for i in 0..<numNodes {
            let next = (i + 1) % numNodes
            let mid = CGPoint(x: (pts[i].x + pts[next].x) / 2, y: (pts[i].y + pts[next].y) / 2)
            path.addQuadCurve(to: mid, control: pts[i])
        }
        path.closeSubpath()
        return path
    }
}

struct SlimeToyView: View {
    @StateObject private var model = SlimePhysicsModel()
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(hex: "#181413").ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Chạm, kéo giãn hoặc ấn lõm chất nhờn Slime")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.75))

                GeometryReader { geo in
                    let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                    Canvas { ctx, size in
                        _ = model.tick
                        let cx = size.width / 2
                        let cy = size.height / 2
                        let r = model.baseRadius

                        // Drop shadow
                        let shadowPath = model.slimePath(cx: cx + 4, cy: cy + 12, scale: 0.95)
                        ctx.fill(shadowPath, with: .color(Color.black.opacity(0.24)))

                        // Soft-body slime
                        let bodyPath = model.slimePath(cx: cx, cy: cy, scale: 1.0)
                        ctx.fill(
                            bodyPath,
                            with: .radialGradient(
                                Gradient(stops: [
                                    .init(color: Color(hex: "#4ADE80"), location: 0.0),
                                    .init(color: Color(hex: "#16A34A"), location: 0.65),
                                    .init(color: Color(hex: "#14532D"), location: 1.0)
                                ]),
                                center: CGPoint(x: cx - r * 0.3, y: cy - r * 0.35),
                                startRadius: 2,
                                endRadius: r * 1.3
                            )
                        )

                        // Specular highlight gloss arc
                        let arcRect = CGRect(
                            x: cx - r * 0.65,
                            y: cy - r * 0.70,
                            width: r * 0.85,
                            height: r * 0.85
                        )
                        var arcPath = Path()
                        arcPath.addArc(
                            center: CGPoint(x: arcRect.midX, y: arcRect.midY),
                            radius: arcRect.width / 2,
                            startAngle: .degrees(190),
                            endAngle: .degrees(265),
                            clockwise: false
                        )
                        ctx.stroke(
                            arcPath,
                            with: .color(Color.white.opacity(0.55)),
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )

                        // Internal micro-bubbles
                        let bubbles: [(CGFloat, CGFloat, CGFloat)] = [
                            (-0.30, 0.10, 6),
                            (0.20, -0.15, 4),
                            (0.15, 0.25, 5)
                        ]
                        for (ox, oy, br) in bubbles {
                            let bRect = CGRect(x: cx + r * ox - br, y: cy + r * oy - br, width: br * 2, height: br * 2)
                            ctx.fill(Path(ellipseIn: bRect), with: .color(Color.white.opacity(0.47)))
                        }
                    }
                    .contentShape(Rectangle())
                    .onAppear { model.updateBounds(width: geo.size.width) }
                    .onChange(of: geo.size.width) { newW in model.updateBounds(width: newW) }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                model.deform(at: value.location, center: center)
                            }
                            .onEnded { _ in
                                AudioHapticEngine.shared.playSlimeSquish(pitch: 1.2)
                            }
                    )
                }

                Button("Đặt lại Slime") {
                    model.reset()
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color(hex: "#16A34A").opacity(0.85)))
            }
            .padding()
        }
        .onReceive(timer) { _ in
            model.step()
        }
    }
}
