import SwiftUI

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

// MARK: - 6. Newton's Cradle
struct NewtonsCradleToyView: View {
    @State private var phase: Double = 0
    @State private var amplitude: Double = 0.0
    @State private var lastHalfCycle: Int = 0
    let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Chạm viên bi đầu hoặc cuối để truyền động lượng")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            Canvas { ctx, size in
                let w = size.width
                let topY: CGFloat = 30
                let stringLen: CGFloat = 170
                let ballR: CGFloat = 24
                let spacing: CGFloat = ballR * 2
                let startX = w * 0.5 - spacing * 2

                // Top wooden bar
                ctx.fill(Path(roundedRect: CGRect(x: startX - 50, y: topY - 10, width: spacing * 4 + 100, height: 16), cornerRadius: 8), with: .color(Color(hex: "#64748B")))

                let swing = sin(phase) * amplitude

                for i in 0..<5 {
                    let anchorX = startX + CGFloat(i) * spacing
                    var theta: Double = 0
                    if i == 0 && swing < 0 { theta = swing }
                    if i == 4 && swing > 0 { theta = swing }

                    let bx = anchorX + sin(theta) * stringLen
                    let by = topY + cos(theta) * stringLen

                    let stringPath = Path { p in
                        p.move(to: CGPoint(x: anchorX, y: topY))
                        p.addLine(to: CGPoint(x: bx, y: by))
                    }
                    ctx.stroke(stringPath, with: .color(.white.opacity(0.6)), lineWidth: 2)

                    let ballRect = CGRect(x: bx - ballR, y: by - ballR, width: ballR * 2, height: ballR * 2)
                    ctx.fill(
                        Path(ellipseIn: ballRect),
                        with: .radialGradient(
                            Gradient(colors: [Color.white, Color(hex: "#94A3B8"), Color(hex: "#334155")]),
                            center: CGPoint(x: bx - 8, y: by - 8),
                            startRadius: 2,
                            endRadius: ballR * 1.4
                        )
                    )
                }
            }
            .frame(height: 280)
            .contentShape(Rectangle())
            .onTapGesture {
                amplitude = 0.72
                AudioHapticEngine.shared.playCradleClack()
            }
            .onReceive(timer) { _ in
                if amplitude > 0.015 {
                    phase += 0.11
                    amplitude *= 0.996
                    let half = Int(phase / .pi)
                    if half != lastHalfCycle {
                        lastHalfCycle = half
                        AudioHapticEngine.shared.playCradleClack()
                    }
                } else {
                    amplitude = 0
                }
            }

            Button {
                amplitude = 0.78
                AudioHapticEngine.shared.playCradleClack()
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

// MARK: - 8. Xylophone (C5 - C6)
struct XylophoneToyView: View {
    let notes = ["C5", "D5", "E5", "F5", "G5", "A5", "B5", "C6"]
    let colors: [Color] = [
        Color(hex: "#EF4444"), Color(hex: "#F97316"), Color(hex: "#EAB308"), Color(hex: "#22C55E"),
        Color(hex: "#06B6D4"), Color(hex: "#3B82F6"), Color(hex: "#8B5CF6"), Color(hex: "#EC4899")
    ]
    @State private var activeBar: Int? = nil

    var body: some View {
        VStack(spacing: 12) {
            Text("Chạm hoặc lướt qua các phím gỗ C5 – C6")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            VStack(spacing: 10) {
                ForEach(0..<8, id: \.self) { i in
                    let widthFraction = 1.0 - CGFloat(i) * 0.055
                    GeometryReader { geo in
                        HStack {
                            Spacer()
                            ZStack {
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(colors[i])
                                    .shadow(color: colors[i].opacity(activeBar == i ? 0.8 : 0.35), radius: activeBar == i ? 12 : 4)
                                HStack {
                                    Circle().fill(Color.white.opacity(0.55)).frame(width: 10, height: 10)
                                    Spacer()
                                    Text(notes[i])
                                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Circle().fill(Color.white.opacity(0.55)).frame(width: 10, height: 10)
                                }
                                .padding(.horizontal, 18)
                            }
                            .frame(width: geo.size.width * widthFraction)
                            .scaleEffect(activeBar == i ? 0.96 : 1.0)
                            Spacer()
                        }
                    }
                    .frame(height: 44)
                    .onTapGesture {
                        playBar(i)
                    }
                }
            }
            .padding(.horizontal, 12)
        }
        .padding()
    }

    private func playBar(_ index: Int) {
        AudioHapticEngine.shared.playXylophoneNote(index)
        withAnimation(.spring(response: 0.15, dampingFraction: 0.5)) {
            activeBar = index
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            if activeBar == index { activeBar = nil }
        }
    }
}

// MARK: - 9. Bamboo Wind Chimes
struct BambooChimesToyView: View {
    @State private var swayAngles: [Double] = [0, 0, 0, 0, 0, 0]
    let lengths: [CGFloat] = [210, 185, 165, 195, 175, 150]

    var body: some View {
        VStack(spacing: 24) {
            Text("Vuốt ngang hoặc chạm vào từng ống tre")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: "#78350F"))
                    .frame(width: 280, height: 18)

                HStack(alignment: .top, spacing: 18) {
                    ForEach(0..<6, id: \.self) { i in
                        VStack(spacing: 0) {
                            Rectangle()
                                .fill(Color.white.opacity(0.5))
                                .frame(width: 2, height: 34)
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "#E6CCB2"), Color(hex: "#B08968"), Color(hex: "#7F5539")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 26, height: lengths[i])
                                .overlay(
                                    Rectangle()
                                        .fill(Color(hex: "#582F0E").opacity(0.45))
                                        .frame(height: 3)
                                )
                        }
                        .rotationEffect(.degrees(swayAngles[i]), anchor: .top)
                        .onTapGesture {
                            triggerChime(i)
                        }
                    }
                }
            }
            .frame(height: 310, alignment: .top)
            .gesture(
                DragGesture()
                    .onEnded { _ in
                        for i in 0..<6 {
                            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.08) {
                                triggerChime(i)
                            }
                        }
                    }
            )

            Button {
                for i in 0..<6 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.1) {
                        triggerChime(i)
                    }
                }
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

    private func triggerChime(_ i: Int) {
        AudioHapticEngine.shared.playBambooChime(i)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.3)) {
            swayAngles[i] = Double.random(in: -16...16)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.4)) {
                swayAngles[i] = 0
            }
        }
    }
}
