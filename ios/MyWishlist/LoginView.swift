import SwiftUI

struct LoginView: View {
    @Environment(WishlistStore.self) private var store

    @State private var mode: AuthMode = .create
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        ScrollView {
        VStack(spacing: 28) {
            Spacer(minLength: 24)

            Circle()
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
                .frame(width: 92, height: 92)
                .overlay {
                    Text("♡")
                        .font(.system(size: 32))
                }
                .shadow(color: .black.opacity(0.12), radius: 8, y: 4)

            Text("MY WISHLIST")
                .font(.system(size: 34, design: .monospaced))

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    authTab("Create", selected: mode == .create) { mode = .create }
                    authTab("Sign In", selected: mode == .signin) { mode = .signin }
                }

                if mode == .create {
                    fieldLabel("Name")
                    TextField("Riya", text: $name)
                        .accessibilityIdentifier("nameField")
                        .textFieldStyle(.plain)
                        .padding(12)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.15)))
                }

                fieldLabel("Email")
                TextField("you@email.com", text: $email)
                    .accessibilityIdentifier("emailField")
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .textFieldStyle(.plain)
                    .padding(12)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.15)))

                fieldLabel("Password")
                SecureField("Password", text: $password)
                    .accessibilityIdentifier("passwordField")
                    .textFieldStyle(.plain)
                    .padding(12)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.15)))

                Button(mode == .create ? "Create Account" : "Sign In") {
                    store.signIn(name: name, email: email)
                }
                .accessibilityIdentifier("authSubmit")
                .font(.system(size: 16, weight: .medium))
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Color(white: 0.18))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .disabled(!canSubmit)
                .opacity(canSubmit ? 1 : 0.45)
            }
            .padding(22)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.black.opacity(0.12)))

            Text("Your dream wishlist,\ndesigned by you.")
                .font(.system(size: 22, design: .monospaced))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 24)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        }
        .background(Color.white)
    }

    private var canSubmit: Bool {
        let hasEmail = email.contains("@")
        let hasPassword = !password.isEmpty
        if mode == .create {
            return hasEmail && hasPassword && !name.trimmingCharacters(in: .whitespaces).isEmpty
        }
        return hasEmail && hasPassword
    }

    private func authTab(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, design: .monospaced))
                .frame(maxWidth: .infinity, minHeight: 36)
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(selected ? Color.black : Color.clear)
                        .frame(height: 2)
                }
        }
        .buttonStyle(.plain)
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 15))
    }
}

private enum AuthMode {
    case create
    case signin
}

#Preview {
    LoginView()
        .environment(WishlistStore())
}
