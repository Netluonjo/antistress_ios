import SwiftUI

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

// MARK: - 4. Squishy Slime
struct SlimeToyView: View {
    @State private var dragOffset: CGSize = .zero
    @State private var squishScale: CGSize = CGSize(width: 1, height: 1)
    @State private var slimeColor: Color = Color(hex: "#22C55E")

    let slimeColors: [Color] = [
        Color(hex: "#22C55E"), Color(hex: "#EC4899"),
        Color(hex: "#06B6D4"), Color(hex: "#A855F7"), Color(hex: "#F59E0B")
    ]

    var body: some View {
        VStack(spacing: 24) {
            Text("Chạm, kéo giãn và bóp mềm chất nhờn Slime")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [slimeColor.opacity(0.95), slimeColor.opacity(0.65)],
                            center: .topLeading,
                            startRadius: 20,
                            endRadius: 150
                        )
                    )
                    .frame(width: 220, height: 220)
                    .overlay(
                        Ellipse()
                            .fill(Color.white.opacity(0.45))
                            .frame(width: 72, height: 34)
                            .rotationEffect(.degrees(-25))
                            .offset(x: -44, y: -56)
                    )
                    .shadow(color: slimeColor.opacity(0.5), radius: 24)
                    .scaleEffect(x: squishScale.width, y: squishScale.height)
                    .offset(dragOffset)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                let dx = max(-85, min(85, value.translation.width))
                                let dy = max(-85, min(85, value.translation.height))
                                let stretchX = 1.0 + abs(dx) / 170.0 - abs(dy) / 340.0
                                let stretchY = 1.0 + abs(dy) / 170.0 - abs(dx) / 340.0
                                withAnimation(.interactiveSpring(response: 0.18, dampingFraction: 0.55)) {
                                    dragOffset = CGSize(width: dx * 0.5, height: dy * 0.5)
                                    squishScale = CGSize(width: max(0.72, stretchX), height: max(0.72, stretchY))
                                }
                            }
                            .onEnded { _ in
                                AudioHapticEngine.shared.playSlimeSquish()
                                withAnimation(.spring(response: 0.45, dampingFraction: 0.35)) {
                                    dragOffset = .zero
                                    squishScale = CGSize(width: 1, height: 1)
                                }
                            }
                    )
            }
            .frame(height: 300)

            HStack(spacing: 14) {
                ForEach(slimeColors, id: \.self) { c in
                    Circle()
                        .fill(c)
                        .frame(width: 36, height: 36)
                        .overlay(Circle().stroke(Color.white, lineWidth: slimeColor == c ? 3 : 0))
                        .onTapGesture {
                            AudioHapticEngine.shared.playSlimeSquish()
                            withAnimation { slimeColor = c }
                        }
                }
            }
        }
        .padding()
    }
}
