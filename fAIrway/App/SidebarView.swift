import SwiftUI

struct SidebarView: View {

    @Binding
    var selection: NavigationItem?

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var showLogin = false

    var body: some View {

        VStack {

            List(
                selection: $selection
            ) {

                Label(
                    "Home",
                    systemImage: "house"
                )
                .tag(
                    NavigationItem.home
                )

                Label(
                    "Rounds",
                    systemImage: "flag"
                )
                .tag(
                    NavigationItem.rounds
                )

                Label(
                    "Clubs",
                    systemImage: "figure.golf"
                )
                .tag(
                    NavigationItem.clubs
                )

                Label(
                    "Performance",
                    systemImage: "chart.line.uptrend.xyaxis"
                )
                .tag(
                    NavigationItem.performance
                )

                Label(
                    "Insights",
                    systemImage: "brain.head.profile"
                )
                .tag(
                    NavigationItem.insights
                )

                Label(
                    "Settings",
                    systemImage: "gearshape"
                )
                .tag(
                    NavigationItem.settings
                )

            }
            .listStyle(
                .sidebar
            )

            Divider()

            Button {

                showLogin = true

            } label: {

                Label(
                    "Sync Golf4Watch",
                    systemImage: "arrow.clockwise"
                )

            }
            .buttonStyle(
                .bordered
            )
            .padding()

        }
        .sheet(
            isPresented: $showLogin
        ) {

            LoginView { email, password, rememberMe in

                appModel.sync(
                    email: email,
                    password: password,
                    rememberMe: rememberMe
                )

            }

        }

    }

}

struct SidebarView_Previews: PreviewProvider {

    static var previews: some View {

        SidebarView(
            selection: .constant(
                .home
            )
        )
        .environmentObject(
            AppModel()
        )

    }

}
