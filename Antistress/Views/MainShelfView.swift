import SwiftUI

struct MainShelfView: View {
    @ObservedObject var audio = AudioHapticEngine.shared
    @State private var selectedCategory: ToyCategory = .all
    @State private var activeToy: ToyKind? = nil

    var filteredToys: [ToyKind] {
        if selectedCategory == .all {
            return ToyKind.allCases
        }
        return ToyKind.allCases.filter { $0.category == selectedCategory }
    }

    let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#0F172A"), Color(hex: "#1E293B")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Antistress Relaxation")
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                        Text("15 đồ chơi xả stress cảm giác, vật lý & thư giãn")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }

                    Spacer()

                    Button {
                        audio.isSoundEnabled.toggle()
                        audio.haptic(.light)
                    } label: {
                        Image(systemName: audio.isSoundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Circle().fill(Color.white.opacity(0.14)))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 12)

                // Category Chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(ToyCategory.allCases) { cat in
                            Button {
                                audio.haptic(.light)
                                withAnimation(.spring(response: 0.25)) {
                                    selectedCategory = cat
                                }
                            } label: {
                                Text(cat.rawValue)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(selectedCategory == cat ? Color(hex: "#0F172A") : .white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(selectedCategory == cat ? Color(hex: "#38BDF8") : Color.white.opacity(0.12))
                                    )
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 6)
                }

                // Toy Shelf Grid
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(filteredToys) { toy in
                            Button {
                                audio.haptic(.medium)
                                activeToy = toy
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(toy.emoji)
                                            .font(.system(size: 36))
                                            .frame(width: 56, height: 56)
                                            .background(
                                                Circle()
                                                    .fill(toy.accentColor.opacity(0.22))
                                            )
                                        Spacer()
                                        Text(toy.category.rawValue)
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundColor(toy.accentColor)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Capsule().fill(toy.accentColor.opacity(0.16)))
                                    }

                                    Text(toy.title)
                                        .font(.system(size: 16, weight: .heavy, design: .rounded))
                                        .foregroundColor(.white)
                                        .lineLimit(1)

                                    Text(toy.subtitle)
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundColor(.white.opacity(0.68))
                                        .lineLimit(2)
                                        .multilineTextAlignment(.leading)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 22)
                                        .fill(Color.white.opacity(0.08))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 22)
                                                .stroke(toy.accentColor.opacity(0.35), lineWidth: 1.5)
                                        )
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(18)
                }
            }
        }
        .fullScreenCover(item: $activeToy) { toy in
            ToyHostView(toy: toy)
        }
    }
}
