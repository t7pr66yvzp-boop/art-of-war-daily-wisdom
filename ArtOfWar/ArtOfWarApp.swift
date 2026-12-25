import SwiftUI

@main
struct ArtOfWarApp: App {
    @StateObject private var store = WisdomStore()
    var body: some Scene {
        WindowGroup { ContentView().environmentObject(store).preferredColorScheme(.dark) }
    }
}
