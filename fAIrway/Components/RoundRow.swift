import SwiftUI


struct RoundRow: View {


    let round: RoundSummary



    var body: some View {


        HStack {


            VStack(
                alignment: .leading,
                spacing: 6
            ) {


                Text(round.course)
                    .font(
                        .headline
                    )


                Text(round.dateText)
                    .font(
                        .subheadline
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )

            }



            Spacer()



            VStack(
                alignment: .trailing,
                spacing: 6
            ) {


                Text(round.scoreText)
                    .font(
                        .title2.bold()
                    )


                Text(round.drivingDistanceText)
                    .font(
                        .subheadline
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )

            }

        }
        .padding(
            .vertical,
            12
        )

    }

}
