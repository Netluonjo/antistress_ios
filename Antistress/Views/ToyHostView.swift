import SwiftUI

struct ToyHostView: View {
    let toy: ToyKind
    @Environment(\.dismiss) var dismiss
    @ObservedObject var audio = AudioHapticEngine.shared

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0F172A"), Color(hex: "#1E293B")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Toolbar
                HStack {
                    Button {
                        audio.haptic(.light)
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 42, height: 42)
                            .background(Circle().fill(Color.white.opacity(0.14)))
                    }

                    Spacer()

                    VStack(spacing: 2) {
                        Text("\(toy.emoji) \(toy.title)")
                            .font(.system(size: 18, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text(toy.subtitle)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    HStack(spacing: 8) {
                        Button {
                            audio.isSoundEnabled.toggle()
                        } label: {
                            Image(systemName: audio.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(audio.isSoundEnabled ? toy.accentColor : .gray)
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }

                        Button {
                            audio.isHapticsEnabled.toggle()
                        } label: {
                            Image(systemName: audio.isHapticsEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(audio.isHapticsEnabled ? toy.accentColor : .gray)
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                Spacer(minLength: 4)

                // Active Toy Playground
                toyView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Spacer(minLength: 4)
            }
        }
    }

    @ViewBuilder
    private var toyView: some View {
        switch toy {
        case .bubbleWrap: BubbleWrapToyView()
        case .popIt: PopItToyView()
        case .switches: SwitchesToyView()
        case .slime: SlimeToyView()
        case .fidgetSpinner: FidgetSpinnerToyView()
        case .newtonsCradle: NewtonsCradleToyView()
        case .penClick: RetractablePenToyView()
        case .xylophone: XylophoneToyView()
        case .bambooChimes: BambooChimesToyView()
        case .lotusPond: LotusPondToyView()
        case .chalkboard: ChalkboardToyView()
        case .windowWipe: WindowWipeToyView()
        case .coinPolish: CoinPolishToyView()
        case .woodChop: WoodChopToyView()
        case .zenGarden: ZenGardenToyView()
        }
    }
}
