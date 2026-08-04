import SwiftUI

struct ContentView: View {

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var selection: NavigationItem? = .home

    var body: some View {

        NavigationSplitView {

            SidebarView(
                selection: $selection
            )

        } detail: {

            switch selection {

            case .home:

                HomeView()

            case .rounds:

                RoundsView()
                
            case .courses:
                
                CoursesView()

            case .clubs:

                ClubsView()

            case .performance:

                Performance()

            case .insights:

                InsightsView()

            case .settings:

                SettingsView()

            case .none:

                HomeView()

            }

        }
        .alert(
            "Sync",
            isPresented:
                Binding(
                    get: {
                        appModel.syncMessage != nil
                    },
                    set: {
                        if !$0 {
                            appModel.syncMessage = nil
                        }
                    }
                )
        ) {

            Button("OK") {

                appModel.syncMessage = nil

            }

        } message: {

            Text(
                appModel.syncMessage ?? ""
            )

        }

    }

}

struct ContentView_Previews: PreviewProvider {

    static var previews: some View {

        ContentView()
            .environmentObject(
                AppModel()
            )

    }

}

