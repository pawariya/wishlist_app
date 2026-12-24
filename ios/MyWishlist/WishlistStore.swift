import Foundation
import Observation

@Observable
final class WishlistStore {
    private let stateKey = "my-wishlist-state"

    var user: User?
    var activeWishlistID: UUID
    var wishlists: [Wishlist]

    init() {
        if ProcessInfo.processInfo.arguments.contains("-resetWishlist") {
            UserDefaults.standard.removeObject(forKey: stateKey)
        }

        let state = Self.load() ?? Self.defaultState()
        user = state.user
        activeWishlistID = state.activeWishlistID
        wishlists = state.wishlists
    }

    var activeWishlist: Wishlist {
        wishlists.first(where: { $0.id == activeWishlistID }) ?? wishlists[0]
    }

    func signIn(name: String, email: String) {
        let cleanedName = Self.clean(name)
        let firstName = cleanedName.split(separator: " ").first.map(String.init)
        let fallback = email.split(separator: "@").first.map(String.init) ?? "Riya"
        let displayName = (firstName?.isEmpty == false ? firstName : nil) ?? fallback

        user = User(name: displayName, email: email)

        if let index = wishlists.indices.first, wishlists[index].name == "My Wishlist" {
            wishlists[index].name = "\(displayName)'s Wishlist"
        }

        save()
    }

    func signOut() {
        user = nil
        save()
    }

    func selectWishlist(_ id: UUID) {
        activeWishlistID = id
        save()
    }

    func addWishlist(named name: String) {
        let wishlist = Wishlist(id: UUID(), name: Self.clean(name).ifEmpty("My Wishlist"), items: [])
        wishlists.append(wishlist)
        activeWishlistID = wishlist.id
        save()
    }

    func addProduct(name: String, price: String, url: String, image: String) {
        let product = Product(
            id: UUID(),
            name: Self.clean(name).ifEmpty("Untitled product"),
            price: Self.clean(price).ifEmpty("Price unavailable"),
            url: url.trimmingCharacters(in: .whitespacesAndNewlines),
            image: image.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        guard let index = wishlists.firstIndex(where: { $0.id == activeWishlistID }) else { return }
        wishlists[index].items.append(product)
        save()
    }

    func removeProduct(_ id: UUID) {
        guard let index = wishlists.firstIndex(where: { $0.id == activeWishlistID }) else { return }
        wishlists[index].items.removeAll { $0.id == id }
        save()
    }

    private func save() {
        let state = AppState(user: user, activeWishlistID: activeWishlistID, wishlists: wishlists)
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: stateKey)
        }
    }

    private static func load() -> AppState? {
        guard let data = UserDefaults.standard.data(forKey: "my-wishlist-state") else { return nil }
        return try? JSONDecoder().decode(AppState.self, from: data)
    }

    private static func defaultState() -> AppState {
        let wishlist = Wishlist(id: UUID(), name: "My Wishlist", items: [])
        return AppState(user: nil, activeWishlistID: wishlist.id, wishlists: [wishlist])
    }

    private static func clean(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }
}

private extension String {
    func ifEmpty(_ fallback: String) -> String {
        isEmpty ? fallback : self
    }
}
