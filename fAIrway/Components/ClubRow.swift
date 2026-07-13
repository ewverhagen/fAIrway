import SwiftUI


struct ClubRow: View {


    let club: ClubSummary



    var body: some View {


        HStack {


            Text(club.name)
                .font(
                    .headline
                )
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )



            Text(
                club.distanceText
            )
            .font(
                .headline
            )
            .frame(
                width: 90,
                alignment: .trailing
            )


        }
        .padding(
            .horizontal,
            16
        )
        .padding(
            .vertical,
            12
        )

    }

}
