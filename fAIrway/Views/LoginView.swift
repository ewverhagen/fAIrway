import SwiftUI

struct LoginView: View {

    @Environment(\.dismiss)
    private var dismiss

    let onSync: (
        String,
        String,
        Bool
    ) -> Void

    @State
    private var email = ""

    @State
    private var password = ""

    @State
    private var rememberMe = true


    var body: some View {

        VStack(
            alignment: .leading,
            spacing: Design.Spacing.large
        ) {

            Text("Golf4Watch Login")
                .font(
                    Design.Font.pageTitle
                )
                .bold()


            Text(
                "Sign in to synchronise your Golf4Watch data."
            )
            .font(
                Design.Font.caption
            )
            .foregroundColor(
                Design.Color.secondaryText
            )


            InfoCard(
                title: "Account"
            ) {

                VStack(
                    spacing: 16
                ) {

                    TextField(
                        "Email",
                        text: $email
                    )
                    .textFieldStyle(
                        .roundedBorder
                    )


                    SecureField(
                        "Password",
                        text: $password
                    )
                    .textFieldStyle(
                        .roundedBorder
                    )


                    Toggle(
                        "Remember me",
                        isOn: $rememberMe
                    )

                }
                .padding(.vertical, 4)

            }


            HStack {

                Spacer()


                Button("Cancel") {

                    dismiss()

                }


                Button("Sync") {

                    if rememberMe {

                        KeychainService.shared.save(
                            email: email,
                            password: password
                        )

                    } else {

                        KeychainService.shared.delete()

                    }


                    onSync(
                        email,
                        password,
                        rememberMe
                    )


                    dismiss()

                }
                .buttonStyle(
                    .borderedProminent
                )
                .disabled(
                    email.isEmpty ||
                    password.isEmpty
                )

            }

        }
        .padding(32)
        .frame(width: 420)
        .onAppear {

            loadCredentials()

        }

    }



    // MARK: - Keychain

    private func loadCredentials() {

        guard let credentials = KeychainService.shared.load()
        else {

            print("No Golf4Watch credentials found")

            return

        }


        email = credentials.email

        password = credentials.password

        rememberMe = true


        print(
            "Loaded Golf4Watch credentials for \(credentials.email)"
        )

    }

}
