import SwiftUI


struct ClubDetailViewLoader: View {


    @EnvironmentObject
    private var appModel: AppModel


    let clubName: String



    var body: some View {


        ClubDetailView(

            club:
                appModel.clubDetail(
                    for: clubName
                )

        )

    }

}
