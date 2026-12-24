import SwiftUI

struct AddProductView: View {
    @Environment(WishlistStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var price = ""
    @State private var url = ""
    @State private var image = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Save a product to this wishlist. A link and image are optional for now.") {
                    TextField("Product name", text: $name)
                        .accessibilityIdentifier("productNameField")
                    TextField("Price", text: $price)
                    TextField("Product link", text: $url)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                    TextField("Image link", text: $image)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                }
            }
            .navigationTitle("Add a product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        store.addProduct(name: name, price: price, url: url, image: image)
                        dismiss()
                    }
                    .accessibilityIdentifier("addProductSubmit")
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddProductView()
        .environment(WishlistStore())
}
