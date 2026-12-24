import SwiftUI

struct ContentView: View {
    @Environment(WishlistStore.self) private var store

    var body: some View {
        if store.user == nil {
            LoginView()
        } else {
            BoardView()
        }
    }
}

#Preview {
    ContentView()
        .environment(WishlistStore())
}
