import SwiftUI
import QuartzCore

// MARK: - 5. Fidget Spinner
struct FidgetSpinnerToyView: View {
    @State private var angle: Double = 0
    @State private var velocity: Double = 0
    @State private var lastDragY: CGFloat? = nil
    let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Tốc độ: \(Int(abs(velocity) * 18)) RPM")
                .font(.system(size: 16, weight: .bold, design: .monospaced))
                .foregroundColor(Color(hex: "#06B6D4"))

            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    let rad = Double(i) * 120.0
                    ZStack {
                        Capsule()
                            .fill(LinearGradient(colors: [Color(hex: "#06B6D4"), Color(hex: "#0284C7")], startPoint: .top, endPoint: .bottom))
                            .frame(width: 48, height: 110)
                            .offset(y: -55)

                        Circle()
                            .fill(Color(hex: "#0F172A"))
                            .frame(width: 64, height: 64)
                            .overlay(Circle().stroke(Color(hex: "#38BDF8"), lineWidth: 6))
                            .offset(y: -95)

                        Circle()
                            .fill(Color(hex: "#94A3B8"))
                            .frame(width: 34, height: 34)
                            .offset(y: -95)
                    }
                    .rotationEffect(.degrees(rad))
                }

                // Center bearing cap
                Circle()
                    .fill(RadialGradient(colors: [Color(hex: "#E2E8F0"), Color(hex: "#64748B")], center: .topLeading, startRadius: 4, endRadius: 34))
                    .frame(width: 64, height: 64)
                    .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 2))
            }
            .frame(width: 280, height: 280)
            .rotationEffect(.degrees(angle))
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let delta = value.predictedEndTranslation.width - value.translation.width + value.predictedEndTranslation.height - value.translation.height
                        velocity = max(-45, min(45, velocity + Double(delta) * 0.04))
                    }
                    .onEnded { _ in
                        AudioHapticEngine.shared.haptic(.medium)
                    }
            )
            .onTapGesture {
                velocity += 22
                AudioHapticEngine.shared.haptic(.medium)
            }
            .onReceive(timer) { _ in
                if abs(velocity) > 0.05 {
                    angle += velocity
                    velocity *= 0.992
                } else {
                    velocity = 0
                }
            }

            HStack(spacing: 16) {
                Button {
                    velocity += 28
                    AudioHapticEngine.shared.haptic(.heavy)
                } label: {
                    Label("Quay mạnh!", systemImage: "tornado")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: "#06B6D4")))
                }

                Button {
                    velocity = 0
                    AudioHapticEngine.shared.haptic(.light)
                } label: {
                    Text("Phanh")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color.white.opacity(0.18)))
                }
            }
        }
        .padding()
    }
}

// MARK: - 6. Newton's Cradle (5-ball pendulum & elastic collision matching Android NewtonsCradleView)
final class CradlePhysicsModel: ObservableObject {
    final class Ball {
        let index: Int
        var anchorX: CGFloat = 0
        var anchorY: CGFloat = 0
        var stringLength: CGFloat = 170
        var radius: CGFloat = 22
        var theta: CGFloat = 0
        var omega: CGFloat = 0
        var isDragging: Bool = false
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0

        init(index: Int) { self.index = index }

        func updatePosition() {
            currentX = anchorX + stringLength * sin(theta)
            currentY = anchorY + stringLength * cos(theta)
        }
    }

    let balls: [Ball] = (0..<5).map { Ball(index: $0) }
    @Published var tick: UInt64 = 0
    private var activeDraggedBall: Ball?
    private var lastFrameTime: TimeInterval = 0
    private var configuredSize: CGSize = .zero

    func configureIfNeeded(size: CGSize) {
        guard size.width > 10, size.height > 10 else { return }
        if abs(configuredSize.width - size.width) < 1 && abs(configuredSize.height - size.height) < 1 { return }
        configuredSize = size

        let ballDiameter = min(size.width * 0.12, 48)
        let ballRadius = ballDiameter / 2
        let stringLen = size.height * 0.45
        let startY = size.height * 0.20
        let centerX = size.width / 2

        for i in 0..<5 {
            let b = balls[i]
            b.radius = ballRadius
            b.stringLength = stringLen
            b.anchorY = startY
            b.anchorX = centerX + CGFloat(i - 2) * (ballRadius * 2)
            b.theta = 0
            b.omega = 0
            b.isDragging = false
            b.updatePosition()
        }
        tick &+= 1
    }

    func step() {
        let now = CACurrentMediaTime()
        defer { lastFrameTime = now }
        guard lastFrameTime > 0 else { return }
        let dt = min(max(CGFloat(now - lastFrameTime), 0.001), 0.033)

        let g: CGFloat = 9.81
        let damping: CGFloat = 0.998

        for b in balls {
            if !b.isDragging {
                let alpha = -(g / max(b.stringLength / 50, 0.5)) * sin(b.theta)
                b.omega += alpha * dt * 4.0
                b.omega *= damping
                b.theta += b.omega * dt * 4.0
            }
            b.updatePosition()
        }

        var collisionOccurred = false
        var maxImpactVel: CGFloat = 0

        for _ in 0..<4 {
            for i in 0..<4 {
                let b1 = balls[i]
                let b2 = balls[i + 1]
                let minDistance = b1.radius + b2.radius
                let currentDist = b2.currentX - b1.currentX

                if currentDist < minDistance {
                    let overlap = minDistance - currentDist
                    if !b1.isDragging && !b2.isDragging {
                        b1.theta -= (overlap / b1.stringLength) * 0.5
                        b2.theta += (overlap / b2.stringLength) * 0.5

                        let relativeVel = b1.omega - b2.omega
                        if relativeVel > 0 {
                            let temp = b1.omega
                            b1.omega = b2.omega * 0.99
                            b2.omega = temp * 0.99
                            if relativeVel > 0.1 {
                                collisionOccurred = true
                                maxImpactVel = max(maxImpactVel, relativeVel)
                            }
                        }
                    } else if b1.isDragging && !b2.isDragging {
                        b2.theta += overlap / b2.stringLength
                        if b2.omega < 0 { b2.omega = 0 }
                    } else if !b1.isDragging && b2.isDragging {
                        b1.theta -= overlap / b1.stringLength
                        if b1.omega > 0 { b1.omega = 0 }
                    }
                    b1.updatePosition()
                    b2.updatePosition()
                }
            }
        }

        if collisionOccurred && maxImpactVel > 0.15 {
            let ratio = Float(min(max(maxImpactVel / 4.0, 0.15), 1.0))
            AudioHapticEngine.shared.playCradleClack(intensity: ratio)
        }
        tick &+= 1
    }

    func handleDragChanged(at location: CGPoint) {
        if activeDraggedBall == nil {
            var closest: Ball?
            var minDist: CGFloat = .greatestFiniteMagnitude
            for b in balls {
                let d = hypot(location.x - b.currentX, location.y - b.currentY)
                if d < b.radius * 2.2 && d < minDist {
                    minDist = d
                    closest = b
                }
            }
            if let b = closest {
                activeDraggedBall = b
                b.isDragging = true
                b.omega = 0
                AudioHapticEngine.shared.haptic(.light)
            }
        }

        if let b = activeDraggedBall {
            let dx = location.x - b.anchorX
            let dy = max(location.y - b.anchorY, b.stringLength * 0.4)
            b.theta = min(max(atan2(dx, dy), -1.1), 1.1)
            b.omega = 0
            b.updatePosition()
            tick &+= 1
        }
    }

    func handleDragEnded() {
        if let b = activeDraggedBall {
            b.isDragging = false
            activeDraggedBall = nil
            AudioHapticEngine.shared.haptic(.light)
        }
    }

    func resetAndStart() {
        for b in balls {
            b.theta = 0
            b.omega = 0
            b.isDragging = false
            b.updatePosition()
        }
        balls[0].theta = -0.55
        balls[0].updatePosition()
        AudioHapticEngine.shared.playCradleClack(intensity: 0.8)
        tick &+= 1
    }
}

struct NewtonsCradleToyView: View {
    @StateObject private var model = CradlePhysicsModel()
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(hex: "#171413").ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Kéo và thả bất kỳ viên bi thép nào")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.75))

                GeometryReader { geo in
                    Canvas { ctx, _ in
                        _ = model.tick
                        let balls = model.balls
                        guard let first = balls.first, let last = balls.last else { return }

                        // Top chrome frame bar
                        let leftAnchor = first.anchorX - first.radius * 2
                        let rightAnchor = last.anchorX + last.radius * 2
                        let barY = first.anchorY
                        var barPath = Path()
                        barPath.move(to: CGPoint(x: leftAnchor, y: barY))
                        barPath.addLine(to: CGPoint(x: rightAnchor, y: barY))
                        ctx.stroke(
                            barPath,
                            with: .color(Color(hex: "#94A3B8")),
                            style: StrokeStyle(lineWidth: 6, lineCap: .round)
                        )

                        // Drop shadows on desk surface
                        let deskY = barY + first.stringLength + first.radius * 1.5
                        for b in balls {
                            let shadowScale = min(max(1.0 - (deskY - b.currentY) / 200, 0.5), 1.2)
                            let sw = b.radius * 1.6 * shadowScale
                            let sh = b.radius * 0.55 * shadowScale
                            let sRect = CGRect(x: b.currentX - sw / 2, y: deskY - sh / 2, width: sw, height: sh)
                            ctx.fill(Path(ellipseIn: sRect), with: .color(Color.black.opacity(0.28)))
                        }

                        // V-shaped suspension strings
                        for b in balls {
                            var sPath = Path()
                            sPath.move(to: CGPoint(x: b.anchorX - 6, y: b.anchorY))
                            sPath.addLine(to: CGPoint(x: b.currentX, y: b.currentY - b.radius))
                            sPath.move(to: CGPoint(x: b.anchorX + 6, y: b.anchorY))
                            sPath.addLine(to: CGPoint(x: b.currentX, y: b.currentY - b.radius))
                            ctx.stroke(sPath, with: .color(Color(white: 0.8, opacity: 0.65)), lineWidth: 1.5)
                        }

                        // Steel balls
                        for b in balls {
                            let rect = CGRect(x: b.currentX - b.radius, y: b.currentY - b.radius, width: b.radius * 2, height: b.radius * 2)
                            ctx.fill(
                                Path(ellipseIn: rect),
                                with: .radialGradient(
                                    Gradient(stops: [
                                        .init(color: .white, location: 0.0),
                                        .init(color: Color(hex: "#E2E8F0"), location: 0.3),
                                        .init(color: Color(hex: "#64748B"), location: 0.75),
                                        .init(color: Color(hex: "#1E293B"), location: 1.0)
                                    ]),
                                    center: CGPoint(x: b.currentX - b.radius * 0.35, y: b.currentY - b.radius * 0.35),
                                    startRadius: 1,
                                    endRadius: b.radius * 1.1
                                )
                            )
                        }
                    }
                    .contentShape(Rectangle())
                    .onAppear { model.configureIfNeeded(size: geo.size) }
                    .onChange(of: geo.size) { newSize in model.configureIfNeeded(size: newSize) }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                model.handleDragChanged(at: value.location)
                            }
                            .onEnded { _ in
                                model.handleDragEnded()
                            }
                    )
                }

                Button {
                    model.resetAndStart()
                } label: {
                    Label("Thả bi va chạm", systemImage: "play.fill")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: "#64748B")))
                }
            }
            .padding()
        }
        .onReceive(timer) { _ in
            model.step()
        }
    }
}

// MARK: - 7. Retractable Click Pen
struct RetractablePenToyView: View {
    @State private var isOut = false
    @State private var clicks = 0
    @State private var strokes: [[CGPoint]] = []
    @State private var current: [CGPoint] = []

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 24) {
                // Clickable Pen Graphic
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hex: "#94A3B8"))
                        .frame(width: 22, height: isOut ? 14 : 28)
                    RoundedRectangle(cornerRadius: 10)
                        .fill(LinearGradient(colors: [Color(hex: "#2563EB"), Color(hex: "#1D4ED8")], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 34, height: 110)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: 0))
                        p.addLine(to: CGPoint(x: 34, y: 0))
                        p.addLine(to: CGPoint(x: 17, y: 36))
                        p.closeSubpath()
                    }
                    .fill(Color(hex: "#CBD5E1"))
                    .frame(width: 34, height: 36)
                    if isOut {
                        Rectangle()
                            .fill(Color(hex: "#1E293B"))
                            .frame(width: 4, height: 12)
                    }
                }
                .animation(.spring(response: 0.18, dampingFraction: 0.6), value: isOut)
                .onTapGesture {
                    isOut.toggle()
                    clicks += 1
                    AudioHapticEngine.shared.playPenClick(out: isOut)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Bấm bút tách tách!")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Đã bấm: \(clicks) lần")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundColor(Color(hex: "#60A5FA"))
                    Text(isOut ? "Ngòi bút ĐANG MỞ — vẽ lên giấy bên dưới" : "Chạm vào bút để bật ngòi")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.75))
                }
            }

            // Scribble Pad
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "#FEFCE8"))
                Canvas { ctx, _ in
                    for s in strokes {
                        var p = Path()
                        if let f = s.first {
                            p.move(to: f)
                            s.dropFirst().forEach { p.addLine(to: $0) }
                            ctx.stroke(p, with: .color(Color(hex: "#1D4ED8")), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                        }
                    }
                    if let f = current.first {
                        var p = Path()
                        p.move(to: f)
                        current.dropFirst().forEach { p.addLine(to: $0) }
                        ctx.stroke(p, with: .color(Color(hex: "#1D4ED8")), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in
                            if isOut { current.append(v.location) }
                        }
                        .onEnded { _ in
                            if !current.isEmpty {
                                strokes.append(current)
                                current = []
                            }
                        }
                )
            }
            .frame(height: 220)

            Button("Xóa giấy nháp") {
                strokes.removeAll()
                AudioHapticEngine.shared.haptic(.light)
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.white.opacity(0.15)))
        }
        .padding()
    }
}

// MARK: - 8. Xylophone (C5 - C6 with slide glissando & mahogany rails matching Android XylophoneView)
final class XylophoneModel: ObservableObject {
    struct KeyBar {
        let index: Int
        let noteName: String
        let color: Color
        var rect: CGRect = .zero
        var strikeAnim: CGFloat = 0
    }

    let noteNames = ["C", "D", "E", "F", "G", "A", "B", "C'"]
    let keyColors: [Color] = [
        Color(hex: "#EF4444"), Color(hex: "#F97316"), Color(hex: "#FBBF24"), Color(hex: "#10B981"),
        Color(hex: "#06B6D4"), Color(hex: "#3B82F6"), Color(hex: "#8B5CF6"), Color(hex: "#EC4899")
    ]

    var keys: [KeyBar] = []
    @Published var tick: UInt64 = 0
    private var lastTouchedKeyIndex: Int = -1
    private var configuredSize: CGSize = .zero

    init() {
        keys = (0..<8).map { KeyBar(index: $0, noteName: noteNames[$0], color: keyColors[$0]) }
    }

    func updateLayout(size: CGSize) {
        guard size.width > 10, size.height > 10 else { return }
        if abs(configuredSize.width - size.width) < 1 && abs(configuredSize.height - size.height) < 1 { return }
        configuredSize = size

        let numKeys = keys.count
        let availableHeight = size.height * 0.80
        let startY = size.height * 0.10
        let keyHeight = availableHeight / CGFloat(numKeys)
        let maxWidth = size.width * 0.90

        for i in 0..<numKeys {
            let factor = 1.0 - (CGFloat(i) / CGFloat(numKeys - 1)) * 0.38
            let kw = maxWidth * factor
            let left = (size.width - kw) / 2
            let top = startY + CGFloat(i) * keyHeight + 4
            let height = max(18, keyHeight - 8)
            keys[i].rect = CGRect(x: left, y: top, width: kw, height: height)
        }
        tick &+= 1
    }

    func stepAnim() {
        var changed = false
        for i in keys.indices {
            if keys[i].strikeAnim > 0 {
                keys[i].strikeAnim = max(0, keys[i].strikeAnim - 0.08)
                changed = true
            }
        }
        if changed { tick &+= 1 }
    }

    func handleTouch(at location: CGPoint) {
        for i in keys.indices {
            if keys[i].rect.contains(location) {
                if lastTouchedKeyIndex != i {
                    keys[i].strikeAnim = 1.0
                    lastTouchedKeyIndex = i
                    AudioHapticEngine.shared.playXylophoneNote(i)
                    tick &+= 1
                }
                return
            }
        }
    }

    func handleTouchEnded() {
        lastTouchedKeyIndex = -1
    }
}

struct XylophoneToyView: View {
    @StateObject private var model = XylophoneModel()
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(hex: "#271815").ignoresSafeArea()

            VStack(spacing: 8) {
                Text("Chạm hoặc lướt tay qua các phím gỗ C – C'")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.75))

                GeometryReader { geo in
                    Canvas { ctx, size in
                        _ = model.tick
                        guard let firstRect = model.keys.first?.rect,
                              let lastRect = model.keys.last?.rect,
                              firstRect.width > 0 else { return }

                        // Dark mahogany rails underneath keys
                        let leftRailX = size.width * 0.16
                        let rightRailX = size.width * 0.84
                        let topRailY = firstRect.minY - 6
                        let botRailY = lastRect.maxY + 6

                        var rails = Path()
                        rails.move(to: CGPoint(x: leftRailX, y: topRailY))
                        rails.addLine(to: CGPoint(x: leftRailX + 24, y: botRailY))
                        rails.move(to: CGPoint(x: rightRailX, y: topRailY))
                        rails.addLine(to: CGPoint(x: rightRailX - 24, y: botRailY))
                        ctx.stroke(
                            rails,
                            with: .color(Color(hex: "#451A03")),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )

                        for key in model.keys {
                            let scale = 1.0 + key.strikeAnim * 0.04
                            let cx = key.rect.midX
                            let cy = key.rect.midY

                            var keyCtx = ctx
                            keyCtx.translateBy(x: cx, y: cy)
                            keyCtx.scaleBy(x: scale, y: scale)
                            keyCtx.translateBy(x: -cx, y: -cy)

                            // Shadow
                            let shadowRect = key.rect.offsetBy(dx: 2, dy: 4)
                            keyCtx.fill(
                                Path(roundedRect: shadowRect, cornerRadius: 10),
                                with: .color(Color.black.opacity(0.32))
                            )

                            // Bar body
                            let barPath = Path(roundedRect: key.rect, cornerRadius: 10)
                            keyCtx.fill(barPath, with: .color(key.color))

                            // Metallic highlight bevel
                            keyCtx.stroke(barPath, with: .color(Color.white.opacity(0.38)), lineWidth: 1.5)

                            // Mounting pins
                            let pinR: CGFloat = 4
                            let leftPin = CGRect(x: key.rect.minX + 12 - pinR, y: cy - pinR, width: pinR * 2, height: pinR * 2)
                            let rightPin = CGRect(x: key.rect.maxX - 12 - pinR, y: cy - pinR, width: pinR * 2, height: pinR * 2)
                            keyCtx.fill(Path(ellipseIn: leftPin), with: .color(Color(hex: "#D1D5DB")))
                            keyCtx.fill(Path(ellipseIn: rightPin), with: .color(Color(hex: "#D1D5DB")))

                            // Note label
                            keyCtx.draw(
                                Text(key.noteName)
                                    .font(.system(size: 16, weight: .heavy, design: .rounded))
                                    .foregroundColor(.white),
                                at: CGPoint(x: cx, y: cy)
                            )
                        }
                    }
                    .contentShape(Rectangle())
                    .onAppear { model.updateLayout(size: geo.size) }
                    .onChange(of: geo.size) { newSize in model.updateLayout(size: newSize) }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                model.handleTouch(at: value.location)
                            }
                            .onEnded { _ in
                                model.handleTouchEnded()
                            }
                    )
                }
            }
            .padding()
        }
        .onReceive(timer) { _ in
            model.stepAnim()
        }
    }
}

// MARK: - 9. Bamboo Wind Chimes (5-tube pendulum + collision physics matching Android BambooChimesView)
final class BambooChimesPhysicsModel: ObservableObject {
    final class Tube {
        let index: Int
        let lengthFactor: CGFloat
        var anchorX: CGFloat = 0
        var anchorY: CGFloat = 0
        var length: CGFloat = 180
        var width: CGFloat = 24
        var angle: CGFloat = 0
        var angularVelocity: CGFloat = 0

        init(index: Int, lengthFactor: CGFloat) {
            self.index = index
            self.lengthFactor = lengthFactor
        }

        func update(dt: CGFloat) {
            let gravity: CGFloat = 25.0
            let damping: CGFloat = 0.985
            let accel = -gravity * sin(angle)
            angularVelocity += accel * dt
            angularVelocity *= damping
            angle += angularVelocity * dt
        }
    }

    let tubes: [Tube] = [
        Tube(index: 0, lengthFactor: 0.65),
        Tube(index: 1, lengthFactor: 0.85),
        Tube(index: 2, lengthFactor: 1.00),
        Tube(index: 3, lengthFactor: 0.80),
        Tube(index: 4, lengthFactor: 0.60)
    ]

    @Published var tick: UInt64 = 0
    private var lastTime: TimeInterval = 0
    private var configuredSize: CGSize = .zero
    private var lastSoundTime: TimeInterval = 0

    func configureIfNeeded(size: CGSize) {
        guard size.width > 10, size.height > 10 else { return }
        if abs(configuredSize.width - size.width) < 1 && abs(configuredSize.height - size.height) < 1 { return }
        configuredSize = size

        let hangerY = size.height * 0.14
        let spacing = (size.width * 0.70) / CGFloat(tubes.count - 1)
        let startX = size.width * 0.15
        let baseLength = size.height * 0.50

        for i in tubes.indices {
            let t = tubes[i]
            t.anchorX = startX + CGFloat(i) * spacing
            t.anchorY = hangerY
            t.length = baseLength * t.lengthFactor
            t.width = min(max(size.width * 0.08, 20), 34)
        }
        tick &+= 1
    }

    func step() {
        let now = CACurrentMediaTime()
        defer { lastTime = now }
        guard lastTime > 0 else { return }
        let dt = min(max(CGFloat(now - lastTime), 0.001), 0.033)

        for t in tubes {
            t.update(dt: dt)
        }
        checkCollisions(now: now)
        tick &+= 1
    }

    private func checkCollisions(now: TimeInterval) {
        for i in 0..<(tubes.count - 1) {
            let t1 = tubes[i]
            let t2 = tubes[i + 1]

            let tipX1 = t1.anchorX + t1.length * sin(t1.angle)
            let tipX2 = t2.anchorX + t2.length * sin(t2.angle)

            if tipX1 + t1.width * 0.6 >= tipX2 - t2.width * 0.6 {
                let relVel = abs(t1.angularVelocity - t2.angularVelocity)
                let temp = t1.angularVelocity
                t1.angularVelocity = t2.angularVelocity * 0.8
                t2.angularVelocity = temp * 0.8

                if relVel > 0.4 && (now - lastSoundTime > 0.06) {
                    lastSoundTime = now
                    AudioHapticEngine.shared.playBambooChime(i)
                }
            }
        }
    }

    func handleTouch(at location: CGPoint) {
        for t in tubes {
            let dx = abs(location.x - t.anchorX)
            if dx < t.width * 1.5 && location.y > t.anchorY && location.y < t.anchorY + t.length + 30 {
                t.angularVelocity = (location.x - t.anchorX) * 0.14
                AudioHapticEngine.shared.haptic(.light)
            }
        }
        tick &+= 1
    }

    func blowWind() {
        for i in tubes.indices {
            tubes[i].angle = (i % 2 == 0) ? 0.25 : -0.25
            tubes[i].angularVelocity = 0
        }
        AudioHapticEngine.shared.playBambooChime(0)
        tick &+= 1
    }
}

struct BambooChimesToyView: View {
    @StateObject private var model = BambooChimesPhysicsModel()
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color(hex: "#1B2A20").ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Vuốt qua các ống tre để chúng đung đưa và va vào nhau")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.75))

                GeometryReader { geo in
                    Canvas { ctx, size in
                        _ = model.tick
                        let hangerY = size.height * 0.14
                        let hangerRect = CGRect(x: size.width * 0.10, y: hangerY - 12, width: size.width * 0.80, height: 16)
                        ctx.fill(Path(roundedRect: hangerRect, cornerRadius: 8), with: .color(Color(hex: "#78350F")))

                        let stringHang: CGFloat = 18

                        for t in model.tubes {
                            var tubeCtx = ctx
                            tubeCtx.translateBy(x: t.anchorX, y: t.anchorY)
                            tubeCtx.rotate(by: .radians(Double(-t.angle)))

                            // Suspension string
                            var strPath = Path()
                            strPath.move(to: .zero)
                            strPath.addLine(to: CGPoint(x: 0, y: stringHang))
                            tubeCtx.stroke(strPath, with: .color(Color(hex: "#A3A3A3")), lineWidth: 1.5)

                            // Bamboo tube body
                            let topY = stringHang
                            let botY = stringHang + t.length
                            let hw = t.width / 2
                            let tubeRect = CGRect(x: -hw, y: topY, width: t.width, height: t.length)
                            tubeCtx.fill(Path(roundedRect: tubeRect, cornerRadius: 5), with: .color(Color(hex: "#D4A373")))

                            // Bamboo nodes / segments
                            let numNodes = max(1, Int(t.length / 55))
                            for n in 1...numNodes {
                                let ny = topY + (t.length / CGFloat(numNodes + 1)) * CGFloat(n)
                                var nodePath = Path()
                                nodePath.move(to: CGPoint(x: -hw, y: ny))
                                nodePath.addLine(to: CGPoint(x: hw, y: ny))
                                tubeCtx.stroke(nodePath, with: .color(Color(hex: "#A98467")), lineWidth: 2.5)
                            }

                            // Hollow angled bottom opening
                            var cutPath = Path()
                            cutPath.move(to: CGPoint(x: -hw, y: botY - 14))
                            cutPath.addLine(to: CGPoint(x: hw, y: botY))
                            cutPath.addLine(to: CGPoint(x: -hw, y: botY))
                            cutPath.closeSubpath()
                            tubeCtx.fill(cutPath, with: .color(Color(hex: "#4A3B32")))
                        }
                    }
                    .contentShape(Rectangle())
                    .onAppear { model.configureIfNeeded(size: geo.size) }
                    .onChange(of: geo.size) { newSize in model.configureIfNeeded(size: newSize) }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                model.handleTouch(at: value.location)
                            }
                    )
                }

                Button {
                    model.blowWind()
                } label: {
                    Label("Gió thổi qua chuông tre", systemImage: "wind")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: "#B08968")))
                }
            }
            .padding()
        }
        .onReceive(timer) { _ in
            model.step()
        }
    }
}
