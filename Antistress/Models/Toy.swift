import SwiftUI

enum ToyCategory: String, CaseIterable, Identifiable {
    case all = "Tất cả"
    case sensory = "Cảm giác"
    case physics = "Vật lý"
    case calm = "Thư giãn"
    var id: String { rawValue }
}

enum ToyKind: String, CaseIterable, Identifiable {
    case bubbleWrap = "bubble_wrap"
    case popIt = "pop_it"
    case switches = "switches"
    case slime = "slime"
    case fidgetSpinner = "fidget_spinner"
    case newtonsCradle = "newtons_cradle"
    case penClick = "pen_click"
    case xylophone = "xylophone"
    case bambooChimes = "bamboo_chimes"
    case lotusPond = "lotus_pond"
    case chalkboard = "chalkboard"
    case windowWipe = "window_wipe"
    case coinPolish = "coin_polish"
    case woodChop = "wood_chop"
    case zenGarden = "zen_garden"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .bubbleWrap: return "Tấm xốp bóng"
        case .popIt: return "Đồ chơi Pop-it"
        case .switches: return "Nút bấm & Công tắc"
        case .slime: return "Chất nhờn Slime"
        case .fidgetSpinner: return "Con quay Spinner"
        case .newtonsCradle: return "Nôi của Newton"
        case .penClick: return "Bút bấm tách tách"
        case .xylophone: return "Đàn phiến gỗ"
        case .bambooChimes: return "Chuông gió tre"
        case .lotusPond: return "Ao sen thư giãn"
        case .chalkboard: return "Bảng phấn"
        case .windowWipe: return "Lau kính sương mù"
        case .coinPolish: return "Làm sạch đồng xu"
        case .woodChop: return "Chẻ củi mộc"
        case .zenGarden: return "Vườn cát Zen"
        }
    }

    var subtitle: String {
        switch self {
        case .bubbleWrap: return "Bóp nổ bong bóng khí xả stress"
        case .popIt: return "Bảng silicon cầu vồng bấm nảy"
        case .switches: return "Công tắc kim loại, arcade & gạt"
        case .slime: return "Bóng dẻo bóp mềm, kéo giãn"
        case .fidgetSpinner: return "Con quay bạc đạn xoay tít"
        case .newtonsCradle: return "5 viên bi thép truyền động lượng"
        case .penClick: return "Bút bi lò xo & vẽ nguệch ngoạc"
        case .xylophone: return "8 phím âm hưởng C5 - C6 thanh thoát"
        case .bambooChimes: return "Ống tre đong đưa gõ lách cách"
        case .lotusPond: return "Vờn sóng nước & ngắm cá Koi bơi"
        case .chalkboard: return "Vẽ phấn màu trên bảng xanh"
        case .windowWipe: return "Gạt sương mờ ngắm hoàng hôn"
        case .coinPolish: return "Đánh bóng đồng tiền vàng cổ xưa"
        case .woodChop: return "Bổ củi gỗ giòn tan với rìu"
        case .zenGarden: return "Cào cát trắng & sỏi sông bình yên"
        }
    }

    var emoji: String {
        switch self {
        case .bubbleWrap: return "🫧"
        case .popIt: return "🌈"
        case .switches: return "🎛️"
        case .slime: return "🟢"
        case .fidgetSpinner: return "🌀"
        case .newtonsCradle: return "⚪"
        case .penClick: return "🖊️"
        case .xylophone: return "🎹"
        case .bambooChimes: return "🎋"
        case .lotusPond: return "🪷"
        case .chalkboard: return "🖍️"
        case .windowWipe: return "🌅"
        case .coinPolish: return "🪙"
        case .woodChop: return "🪓"
        case .zenGarden: return "🪨"
        }
    }

    var category: ToyCategory {
        switch self {
        case .bubbleWrap, .popIt, .switches, .slime:
            return .sensory
        case .fidgetSpinner, .newtonsCradle, .penClick, .xylophone, .bambooChimes:
            return .physics
        case .lotusPond, .chalkboard, .windowWipe, .coinPolish, .woodChop, .zenGarden:
            return .calm
        }
    }

    var accentColor: Color {
        switch self {
        case .bubbleWrap: return Color(hex: "#00B4D8")
        case .popIt: return Color(hex: "#FF4365")
        case .switches: return Color(hex: "#EAB308")
        case .slime: return Color(hex: "#22C55E")
        case .fidgetSpinner: return Color(hex: "#06B6D4")
        case .newtonsCradle: return Color(hex: "#94A3B8")
        case .penClick: return Color(hex: "#2563EB")
        case .xylophone: return Color(hex: "#F97316")
        case .bambooChimes: return Color(hex: "#D4A373")
        case .lotusPond: return Color(hex: "#0284C7")
        case .chalkboard: return Color(hex: "#15803D")
        case .windowWipe: return Color(hex: "#6366F1")
        case .coinPolish: return Color(hex: "#EAB308")
        case .woodChop: return Color(hex: "#B45309")
        case .zenGarden: return Color(hex: "#A8A29E")
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 128, 128, 128)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
