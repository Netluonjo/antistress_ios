import SwiftUI
import QuartzCore

// MARK: - 10. Lotus Pond & Koi Fish
struct PondRipple: Identifiable {
    let id = UUID()
    let center: CGPoint
    var radius: CGFloat = 6
    var opacity: Double = 0.85
}

struct LotusPondToyView: View {
    @State private var ripples: [PondRipple] = []
    @State private var koiPhase: Double = 0
    let timer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#0369A1"), Color(hex: "#0C4A6E")], startPoint: .top, endPoint: .bottom)
                .clipShape(RoundedRectangle(cornerRadius: 28))

            Canvas { ctx, size in
                // Animated Koi Fish
                let koi1X = size.width * 0.5 + cos(koiPhase) * size.width * 0.28
                let koi1Y = size.height * 0.45 + sin(koiPhase * 1.4) * size.height * 0.22
                ctx.fill(Path(ellipseIn: CGRect(x: koi1X - 18, y: koi1Y - 9, width: 36, height: 18)), with: .color(Color(hex: "#F97316")))
                ctx.fill(Path(ellipseIn: CGRect(x: koi1X - 6, y: koi1Y - 6, width: 12, height: 12)), with: .color(.white))

                let koi2X = size.width * 0.5 + cos(koiPhase + 2.8) * size.width * 0.24
                let koi2Y = size.height * 0.58 + sin(koiPhase * 1.1 + 1.0) * size.height * 0.18
                ctx.fill(Path(ellipseIn: CGRect(x: koi2X - 16, y: koi2Y - 8, width: 32, height: 16)), with: .color(Color(hex: "#EF4444")))

                // Floating Lotus Pads
                ctx.fill(Path(ellipseIn: CGRect(x: 34, y: 44, width: 76, height: 70)), with: .color(Color(hex: "#15803D")))
                ctx.fill(Path(ellipseIn: CGRect(x: size.width - 110, y: size.height - 120, width: 82, height: 74)), with: .color(Color(hex: "#166534")))
                // Pink Lotus Blossom
                ctx.fill(Path(ellipseIn: CGRect(x: 56, y: 62, width: 30, height: 30)), with: .color(Color(hex: "#F472B6")))
                ctx.fill(Path(ellipseIn: CGRect(x: 65, y: 71, width: 12, height: 12)), with: .color(Color(hex: "#FACC15")))

                // Water Ripples
                for r in ripples {
                    let rect = CGRect(x: r.center.x - r.radius, y: r.center.y - r.radius, width: r.radius * 2, height: r.radius * 2)
                    ctx.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(r.opacity)), lineWidth: 2.2)
                }
            }
            .gesture(
                SpatialTapGesture()
                    .onEnded { v in
                        ripples.append(PondRipple(center: v.location))
                        AudioHapticEngine.shared.playWaterDrop()
                    }
            )
            .onReceive(timer) { _ in
                koiPhase += 0.03
                for i in ripples.indices {
                    ripples[i].radius += 3.2
                    ripples[i].opacity -= 0.025
                }
                ripples.removeAll { $0.opacity <= 0 }
            }
        }
        .padding()
    }
}

// MARK: - 11. Chalkboard
struct ChalkStroke {
    var points: [CGPoint]
    var color: Color
}

struct ChalkboardToyView: View {
    @State private var strokes: [ChalkStroke] = []
    @State private var current: ChalkStroke? = nil
    @State private var chalkColor: Color = .white
    let chalks: [Color] = [.white, Color(hex: "#FEF08A"), Color(hex: "#F9A8D4"), Color(hex: "#93C5FD"), Color(hex: "#86EFAC")]

    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(hex: "#14532D"))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(hex: "#92400E"), lineWidth: 10))

                Canvas { ctx, _ in
                    for s in strokes {
                        if let f = s.points.first {
                            var p = Path()
                            p.move(to: f)
                            s.points.dropFirst().forEach { p.addLine(to: $0) }
                            ctx.stroke(p, with: .color(s.color.opacity(0.88)), style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
                        }
                    }
                    if let c = current, let f = c.points.first {
                        var p = Path()
                        p.move(to: f)
                        c.points.dropFirst().forEach { p.addLine(to: $0) }
                        ctx.stroke(p, with: .color(c.color.opacity(0.88)), style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in
                            if current == nil {
                                current = ChalkStroke(points: [v.location], color: chalkColor)
                            } else {
                                current?.points.append(v.location)
                            }
                        }
                        .onEnded { _ in
                            if let c = current { strokes.append(c); current = nil }
                        }
                )
            }

            HStack(spacing: 14) {
                ForEach(chalks, id: \.self) { c in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(c)
                        .frame(width: 34, height: 18)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.black, lineWidth: chalkColor == c ? 2.5 : 0))
                        .onTapGesture {
                            chalkColor = c
                            AudioHapticEngine.shared.haptic(.light)
                        }
                }
                Spacer()
                Button("Lau bảng") {
                    strokes.removeAll()
                    AudioHapticEngine.shared.haptic(.medium)
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color(hex: "#92400E")))
            }
        }
        .padding()
    }
}

// MARK: - 12. Foggy Window Wipe
struct WindowWipeToyView: View {
    @State private var wipedPoints: [CGPoint] = []

    var body: some View {
        VStack(spacing: 14) {
            Text("Vuốt tay lau lớp sương mờ để ngắm hoàng hôn 🌅")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            ZStack {
                // Gorgeous Sunset Behind Glass
                LinearGradient(
                    colors: [Color(hex: "#312E81"), Color(hex: "#EC4899"), Color(hex: "#F59E0B"), Color(hex: "#FEF08A")],
                    startPoint: .top,
                    endPoint: .bottom
                )
                VStack {
                    Spacer()
                    Circle()
                        .fill(Color(hex: "#FEF08A"))
                        .frame(width: 90, height: 90)
                        .shadow(color: Color(hex: "#F59E0B"), radius: 24)
                    Rectangle()
                        .fill(Color(hex: "#1E1B4B").opacity(0.85))
                        .frame(height: 110)
                }

                // Fog Layer with Clear Wiped Trail
                Canvas { ctx, size in
                    ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: "#E2E8F0").opacity(0.88)))
                    ctx.blendMode = .destinationOut
                    for pt in wipedPoints {
                        ctx.fill(Path(ellipseIn: CGRect(x: pt.x - 28, y: pt.y - 28, width: 56, height: 56)), with: .color(.black))
                    }
                }
                .compositingGroup()
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in
                            wipedPoints.append(v.location)
                            if wipedPoints.count % 8 == 0 { AudioHapticEngine.shared.haptic(.soft) }
                        }
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.25), lineWidth: 4))

            Button("Làm mờ kính lại") {
                wipedPoints.removeAll()
                AudioHapticEngine.shared.haptic(.light)
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Capsule().fill(Color(hex: "#6366F1")))
        }
        .padding()
    }
}

// MARK: - 13. Coin Polish (Real tarnish/verdigris erasing matching Android CoinPolishView)
private struct PolishStroke {
    var points: [CGPoint]
}

struct CoinPolishToyView: View {
    @State private var strokes: [PolishStroke] = []
    @State private var currentPoints: [CGPoint] = []
    @State private var lastSoundTime: TimeInterval = 0

    // Deterministic verdigris patina spots (normalized offset angle & distance ratio & radius)
    private let patinaSpots: [(angle: Double, distRatio: CGFloat, radius: CGFloat)] = {
        var state: UInt64 = 123
        func nextDouble() -> Double {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            return Double((state >> 33) & 0xFFFFFFFF) / Double(UInt32.max)
        }
        return (0..<40).map { _ in
            (
                angle: nextDouble() * 2 * .pi,
                distRatio: CGFloat(nextDouble()) * 0.85,
                radius: 8 + CGFloat(nextDouble()) * 13
            )
        }
    }()

    var body: some View {
        ZStack {
            Color(hex: "#450A0A").ignoresSafeArea()

            VStack(spacing: 16) {
                Text("Chà nhẹ tay lên đồng xu để đánh bóng lớp gỉ sét!")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))

                GeometryReader { _ in
                    Canvas { ctx, size in
                        let cx = size.width / 2
                        let cy = size.height / 2
                        let radius = min(size.width * 0.38, 160)

                        // 1. Coin drop shadow
                        let shadowRect = CGRect(
                            x: cx + 4 - radius * 1.02,
                            y: cy + 9 - radius * 1.02,
                            width: radius * 2.04,
                            height: radius * 2.04
                        )
                        ctx.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.35)))

                        // 2. Gleaming brilliant gold coin base
                        let coinRect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)
                        ctx.fill(
                            Path(ellipseIn: coinRect),
                            with: .radialGradient(
                                Gradient(stops: [
                                    .init(color: Color(hex: "#FEF08A"), location: 0.0),
                                    .init(color: Color(hex: "#F59E0B"), location: 0.65),
                                    .init(color: Color(hex: "#B45309"), location: 1.0)
                                ]),
                                center: CGPoint(x: cx - radius * 0.3, y: cy - radius * 0.35),
                                startRadius: 2,
                                endRadius: radius * 1.3
                            )
                        )

                        // Outer coin milled edge (2 rings + 48 beaded dots)
                        let outerRim = CGRect(x: cx - radius * 0.95, y: cy - radius * 0.95, width: radius * 1.90, height: radius * 1.90)
                        let innerRim = CGRect(x: cx - radius * 0.90, y: cy - radius * 0.90, width: radius * 1.80, height: radius * 1.80)
                        ctx.stroke(Path(ellipseIn: outerRim), with: .color(Color(hex: "#78350F")), lineWidth: 3)
                        ctx.stroke(Path(ellipseIn: innerRim), with: .color(Color(hex: "#78350F")), lineWidth: 3)

                        for i in 0..<48 {
                            let ang = (Double(i) / 48.0) * 2.0 * .pi
                            let dx = cx + radius * 0.925 * CGFloat(cos(ang))
                            let dy = cy + radius * 0.925 * CGFloat(sin(ang))
                            let dotRect = CGRect(x: dx - 2, y: dy - 2, width: 4, height: 4)
                            ctx.fill(Path(ellipseIn: dotRect), with: .color(Color(hex: "#FEF08A")))
                        }

                        // 3. Central classical relief (sunburst rays + 5-point star)
                        let centerCircle = CGRect(x: cx - radius * 0.35, y: cy - radius * 0.35, width: radius * 0.70, height: radius * 0.70)
                        ctx.fill(Path(ellipseIn: centerCircle), with: .color(Color(hex: "#FEF08A")))

                        var raysPath = Path()
                        for i in 0..<12 {
                            let ang = Double(i) * 30.0 * .pi / 180.0
                            let x1 = cx + radius * 0.42 * CGFloat(cos(ang))
                            let y1 = cy + radius * 0.42 * CGFloat(sin(ang))
                            let x2 = cx + radius * 0.65 * CGFloat(cos(ang))
                            let y2 = cy + radius * 0.65 * CGFloat(sin(ang))
                            raysPath.move(to: CGPoint(x: x1, y: y1))
                            raysPath.addLine(to: CGPoint(x: x2, y: y2))
                        }
                        ctx.stroke(
                            raysPath,
                            with: .color(Color(hex: "#FBBF24")),
                            style: StrokeStyle(lineWidth: 2.5, lineCap: .round)
                        )

                        let starPath = makeStarPath(cx: cx, cy: cy, points: 5, outerR: radius * 0.22, innerR: radius * 0.10)
                        ctx.fill(starPath, with: .color(Color(hex: "#FFFBEB")))

                        // 4. Tarnished grime & verdigris layer erased by user's strokes
                        ctx.drawLayer { layerCtx in
                            layerCtx.fill(Path(ellipseIn: coinRect), with: .color(Color(hex: "#27272A")))

                            let patinaColor = Color(red: 4 / 255, green: 120 / 255, blue: 87 / 255, opacity: 160 / 255)
                            for spot in patinaSpots {
                                let dist = spot.distRatio * radius
                                let px = cx + dist * CGFloat(cos(spot.angle))
                                let py = cy + dist * CGFloat(sin(spot.angle))
                                let spotRect = CGRect(x: px - spot.radius, y: py - spot.radius, width: spot.radius * 2, height: spot.radius * 2)
                                layerCtx.fill(Path(ellipseIn: spotRect), with: .color(patinaColor))
                            }

                            layerCtx.blendMode = .destinationOut
                            let eraseStyle = StrokeStyle(lineWidth: 32, lineCap: .round, lineJoin: .round)

                            for s in strokes {
                                if let path = strokePath(from: s.points) {
                                    layerCtx.stroke(path, with: .color(.black), style: eraseStyle)
                                }
                            }
                            if let path = strokePath(from: currentPoints) {
                                layerCtx.stroke(path, with: .color(.black), style: eraseStyle)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                currentPoints.append(value.location)
                                let now = CACurrentMediaTime()
                                if now - lastSoundTime > 0.13 {
                                    lastSoundTime = now
                                    AudioHapticEngine.shared.playSparkle()
                                }
                            }
                            .onEnded { _ in
                                if !currentPoints.isEmpty {
                                    strokes.append(PolishStroke(points: currentPoints))
                                    currentPoints = []
                                }
                            }
                    )
                }

                Button("Lấy đồng xu cũ mới") {
                    strokes.removeAll()
                    currentPoints.removeAll()
                    AudioHapticEngine.shared.haptic(.light)
                }
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Capsule().fill(Color(hex: "#CA8A04")))
            }
            .padding()
        }
    }

    private func strokePath(from points: [CGPoint]) -> Path? {
        guard let first = points.first else { return nil }
        var p = Path()
        if points.count == 1 {
            p.addEllipse(in: CGRect(x: first.x - 16, y: first.y - 16, width: 32, height: 32))
        } else {
            p.move(to: first)
            for pt in points.dropFirst() {
                p.addLine(to: pt)
            }
        }
        return p
    }

    private func makeStarPath(cx: CGFloat, cy: CGFloat, points: Int, outerR: CGFloat, innerR: CGFloat) -> Path {
        var path = Path()
        let step = Double.pi / Double(points)
        var angle = -Double.pi / 2.0
        path.move(to: CGPoint(x: cx + outerR * CGFloat(cos(angle)), y: cy + outerR * CGFloat(sin(angle))))
        for i in 0..<(points * 2) {
            let r = (i % 2 == 1) ? outerR : innerR
            path.addLine(to: CGPoint(x: cx + r * CGFloat(cos(angle)), y: cy + r * CGFloat(sin(angle))))
            angle += step
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - 14. Wood Chop
struct WoodChopToyView: View {
    @State private var choppedCount = 0
    @State private var isSplit = false
    @State private var axeAngle: Double = -35

    var body: some View {
        VStack(spacing: 24) {
            Text("Số khúc củi đã chẻ: \(choppedCount)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(Color(hex: "#F59E0B"))

            ZStack {
                // Chopping Stump
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#78350F"))
                    .frame(width: 170, height: 80)
                    .offset(y: 90)

                // Log (Whole or Split into 2 halves)
                HStack(spacing: isSplit ? 54 : 0) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient(colors: [Color(hex: "#D97706"), Color(hex: "#92400E")], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 44, height: 110)
                        .rotationEffect(.degrees(isSplit ? -22 : 0))

                    RoundedRectangle(cornerRadius: 8)
                        .fill(LinearGradient(colors: [Color(hex: "#B45309"), Color(hex: "#78350F")], startPoint: .leading, endPoint: .trailing))
                        .frame(width: 44, height: 110)
                        .rotationEffect(.degrees(isSplit ? 22 : 0))
                }
                .offset(y: isSplit ? 20 : 0)

                // Axe
                Text("🪓")
                    .font(.system(size: 72))
                    .rotationEffect(.degrees(axeAngle))
                    .offset(x: 64, y: -70)
            }
            .frame(height: 280)
            .contentShape(Rectangle())
            .onTapGesture {
                chopLog()
            }

            Button {
                chopLog()
            } label: {
                Text("Bổ củi! 🪓")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 30)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(Color(hex: "#B45309")))
            }
        }
        .padding()
    }

    private func chopLog() {
        AudioHapticEngine.shared.playWoodChop()
        withAnimation(.easeIn(duration: 0.1)) {
            axeAngle = 15
            isSplit = true
        }
        choppedCount += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.spring()) {
                axeAngle = -35
                isSplit = false
            }
        }
    }
}

// MARK: - 15. Zen Sand Garden
struct ZenGardenToyView: View {
    @State private var rakePaths: [[CGPoint]] = []
    @State private var currentPath: [CGPoint] = []

    var body: some View {
        VStack(spacing: 14) {
            Text("Vuốt nhẹ để cào cát trắng thư giãn tâm trí")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            ZStack {
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color(hex: "#F5F5F4"))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color(hex: "#78716C"), lineWidth: 10))

                Canvas { ctx, size in
                    let drawRake: ([CGPoint]) -> Void = { pts in
                        guard pts.count > 1 else { return }
                        for offset in [-10.0, 0.0, 10.0] {
                            var p = Path()
                            p.move(to: CGPoint(x: pts[0].x, y: pts[0].y + offset))
                            for pt in pts.dropFirst() {
                                p.addLine(to: CGPoint(x: pt.x, y: pt.y + offset))
                            }
                            ctx.stroke(p, with: .color(Color(hex: "#D6D3D1")), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                        }
                    }
                    rakePaths.forEach(drawRake)
                    drawRake(currentPath)

                    // River Zen Stones
                    ctx.fill(Path(ellipseIn: CGRect(x: size.width * 0.24, y: size.height * 0.28, width: 58, height: 42)), with: .color(Color(hex: "#57534E")))
                    ctx.fill(Path(ellipseIn: CGRect(x: size.width * 0.62, y: size.height * 0.62, width: 46, height: 34)), with: .color(Color(hex: "#44403C")))
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { v in
                            currentPath.append(v.location)
                            if currentPath.count % 12 == 0 { AudioHapticEngine.shared.haptic(.soft) }
                        }
                        .onEnded { _ in
                            if !currentPath.isEmpty {
                                rakePaths.append(currentPath)
                                currentPath = []
                            }
                        }
                )
            }

            Button("San phẳng cát") {
                rakePaths.removeAll()
                AudioHapticEngine.shared.haptic(.light)
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Capsule().fill(Color(hex: "#78716C")))
        }
        .padding()
    }
}
