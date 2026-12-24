import SwiftUI

struct BoardView: View {
    @Environment(WishlistStore.self) private var store

    @State private var showProductSheet = false
    @State private var showWishlistSheet = false

    private let columns = [
        GridItem(.flexible(), spacing: 0),
        GridItem(.flexible(), spacing: 0),
    ]

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(Color.black)

            if store.activeWishlist.items.isEmpty {
                Text("Tap plus and add a product.\nYour wishlist starts here.")
                    .font(.system(size: 20, design: .monospaced))
                    .multilineTextAlignment(.center)
                    .padding(.top, 48)
                    .padding(.horizontal, 24)
            }

            ScrollView {
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(store.activeWishlist.items) { product in
                        ProductCell(product: product) {
                            store.removeProduct(product.id)
                        }
                    }
                }
            }
        }
        .background(Color(red: 0.984, green: 0.984, blue: 0.980))
        .sheet(isPresented: $showProductSheet) {
            AddProductView()
        }
        .sheet(isPresented: $showWishlistSheet) {
            NewWishlistView()
        }
    }

    private var header: some View {
        HStack(spacing: 0) {
            Menu {
                Button("Add product") { showProductSheet = true }
                    .accessibilityIdentifier("addProductMenu")
                Button("New wishlist") { showWishlistSheet = true }
                    .accessibilityIdentifier("newWishlistMenu")
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 88)
                    .background(Color.black)
            }
            .accessibilityIdentifier("openMenu")
            .accessibilityLabel("Open menu")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(store.wishlists) { wishlist in
                        Button {
                            store.selectWishlist(wishlist.id)
                        } label: {
                            Text(wishlist.name.uppercased())
                                .font(.system(size: 16, design: .monospaced))
                                .underline()
                                .lineLimit(1)
                                .padding(.horizontal, 14)
                                .frame(minWidth: 148, maxWidth: 220, minHeight: 88, maxHeight: 88)
                                .background(wishlist.id == store.activeWishlistID ? Color(white: 0.97) : Color.white)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("wishlistTab-\(wishlist.name)")
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(Color.black).frame(width: 2)
                        }
                    }
                }
            }

            Button("SIGN OUT") {
                store.signOut()
            }
            .accessibilityIdentifier("signOut")
            .buttonStyle(.plain)
            .font(.system(size: 11, design: .monospaced))
            .padding(.horizontal, 10)
            .frame(height: 88)
            .background(Color.white)
        }
        .frame(height: 88)
        .background(Color.white)
    }
}

private struct ProductCell: View {
    let product: Product
    let onRemove: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                Button("x", action: onRemove)
                    .font(.system(size: 13, design: .monospaced))
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .overlay(Capsule().stroke(Color.black))
            }

            if let url = URL(string: product.image), !product.image.isEmpty {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    fallback
                }
                .frame(height: 140)
            } else {
                fallback
            }

            if let url = URL(string: product.url), !product.url.isEmpty {
                Link(product.name, destination: url)
                    .font(.system(size: 16, design: .monospaced))
                    .multilineTextAlignment(.center)
            } else {
                Text(product.name)
                    .font(.system(size: 16, design: .monospaced))
                    .multilineTextAlignment(.center)
            }

            Text(product.price)
                .font(.system(size: 14, design: .monospaced))
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 260, alignment: .top)
        .overlay(Rectangle().stroke(Color.black.opacity(0.12)))
    }

    private var fallback: some View {
        Text(String(product.name.prefix(1)).uppercased())
            .font(.system(size: 56, design: .monospaced))
            .frame(maxWidth: .infinity, minHeight: 140)
            .overlay(Rectangle().stroke(Color.black.opacity(0.08)))
    }
}

#Preview {
    BoardView()
        .environment(WishlistStore())
}
