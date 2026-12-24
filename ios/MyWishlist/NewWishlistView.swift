import SwiftUI

struct NewWishlistView: View {
    @Environment(WishlistStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Make a personal list, a gift list, or a wishlist for someone else.") {
                    TextField("Gift list", text: $name)
                        .accessibilityIdentifier("wishlistNameField")
                }
            }
            .navigationTitle("New wishlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        store.addWishlist(named: name)
                        dismiss()
                    }
                    .accessibilityIdentifier("createWishlistSubmit")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    NewWishlistView()
        .environment(WishlistStore())
}
