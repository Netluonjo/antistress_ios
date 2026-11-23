import SwiftUI

@main
struct AntistressApp: App {
    var body: some Scene {
        WindowGroup {
            MainShelfView()
                .preferredColorScheme(.dark)
        }
    }
}
