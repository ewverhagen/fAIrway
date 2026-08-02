import SwiftUI

/// Shown in place of a screen's real content when there's no synced round
/// data yet — a fresh install, or a fresh Debug build whose bundled
/// `Resources` don't carry over any previously-downloaded round HTML (see
/// `PythonEngine.hasDownloadedRounds`).
///
/// Without this, several screens would otherwise silently show zeroed-out
/// dashboards, charts, and lists — `PythonDataService` falls back to an
/// empty/zeroed model on any Python failure, including "there's nothing to
/// parse yet," which looks identical to "you genuinely shot a 0."
struct NoDataView: View {

    var message = "Sync your Golf4Watch account to see your rounds, stats, and insights here."

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var showLogin = false

    var body: some View {

        VStack(spacing: Design.Spacing.medium) {

            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 40))
                .foregroundColor(Design.Color.secondaryText)

            Text("No Data Yet")
                .font(Design.Font.pageTitle)
                .bold()

            Text(message)
                .font(Design.Font.caption)
                .foregroundColor(Design.Color.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 360)

            Button {

                showLogin = true

            } label: {

                Label(
                    "Sync Golf4Watch",
                    systemImage: "arrow.clockwise"
                )

            }
            .buttonStyle(.borderedProminent)
            .padding(.top, Design.Spacing.small)

        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .padding(Design.Spacing.xLarge)
        .sheet(isPresented: $showLogin) {

            LoginView()
                .environmentObject(appModel)

        }

    }

}

struct NoDataView_Previews: PreviewProvider {

    static var previews: some View {

        NoDataView()
            .environmentObject(AppModel())
            .frame(width: 500, height: 400)

    }

}
