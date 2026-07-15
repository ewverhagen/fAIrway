import SwiftUI

struct ClubDetailViewLoader: View {

    @EnvironmentObject
    private var appModel: AppModel

    let clubName: String

    @State
    private var club: ClubDetail?

    var body: some View {

        Group {

            if let club {

                ClubDetailView(
                    club: club
                )

            } else {

                ProgressView()

            }

        }
        .task {

            guard club == nil else {
                return
            }

            club = appModel.clubDetail(
                for: clubName
            )

        }

    }

}
