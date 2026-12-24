import Foundation

struct Product: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var price: String
    var url: String
    var image: String
}

struct Wishlist: Identifiable, Codable, Equatable {
    var id: UUID
    var name: String
    var items: [Product]
}

struct User: Codable, Equatable {
    var name: String
    var email: String
}

struct AppState: Codable, Equatable {
    var user: User?
    var activeWishlistID: UUID
    var wishlists: [Wishlist]
}
