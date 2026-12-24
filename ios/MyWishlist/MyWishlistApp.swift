import SwiftUI

@main
struct MyWishlistApp: App {
    @State private var store = WishlistStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
