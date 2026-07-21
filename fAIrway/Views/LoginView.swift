import SwiftUI

struct LoginView: View {

    @Environment(\.dismiss)
    private var dismiss

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var email = ""

    @State
    private var password = ""

    @State
    private var rememberMe = true

    var body: some View {

        VStack(alignment: .leading,
               spacing: Design.Spacing.large) {

            Text("Golf4Watch Login")
                .font(Design.Font.pageTitle)
                .bold()

            Text("Sign in to synchronise your Golf4Watch data.")
                .font(Design.Font.caption)
                .foregroundColor(Design.Color.secondaryText)

            InfoCard(title: "Account") {

                VStack(spacing: 16) {

                    TextField("Email", text: $email)
                        .textFieldStyle(.roundedBorder)

                    SecureField("Password", text: $password)
                        .textFieldStyle(.roundedBorder)

                    Toggle("Remember me",
                           isOn: $rememberMe)
                }
                .padding(.vertical, 4)
            }

            HStack {

                Spacer()

                Button("Cancel") {
                    dismiss()
                }

                Button("Sync") {

                    Task {

                        await appModel.sync(
                            email: email,
                            password: password,
                            rememberMe: rememberMe
                        )

                        dismiss()

                    }

                }
                .buttonStyle(.borderedProminent)
                .disabled(
                    email.isEmpty ||
                    password.isEmpty ||
                    appModel.isSyncing
                )
            }

            if appModel.isSyncing {

                HStack {

                    ProgressView()

                    Text("Synchronising Golf4Watch...")
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                }

            }

        }
        .padding(32)
        .frame(width: 420)
        .onAppear(perform: loadCredentials)

    }

    // MARK: - Keychain

    private func loadCredentials() {

        guard let credentials =
            KeychainService.shared.load()
        else { return }

        email = credentials.email
        password = credentials.password
        rememberMe = true
    }

}
