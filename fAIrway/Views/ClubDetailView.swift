import SwiftUI


struct ClubDetailView: View {


    let club: ClubDetail



    var body: some View {


        ScrollView {


            VStack(
                alignment: .leading,
                spacing: 32
            ) {


                // MARK: Header

                VStack(
                    alignment: .leading,
                    spacing: 8
                ) {


                    Text(club.name)
                        .font(
                            .system(
                                size: 42,
                                weight: .bold
                            )
                        )


                    Text(
                        "Number of shots: \(club.shotsRecordedText)"
                    )
                    .font(
                        .title3
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )

                }



                InfoCard(
                    title: "Distance"
                ) {

                    VStack(
                        spacing: 0
                    ) {

                        MetricRow(
                            title: "Typical Distance",
                            value: club.averageDistanceText
                        )

                        Divider()

                        MetricRow(
                            title: "Best 5% Distance",
                            value: club.longestDistanceText
                        )

                    }

                }



                // MARK: Accuracy

                InfoCard(
                    title: "Accuracy"
                ) {


                    VStack(
                        spacing: 0
                    ) {


                        MetricRow(
                            title: "Average Offline",
                            value:
                                club.averageLateralText
                        )


                        Divider()


                        MetricRow(
                            title: "Dispersion",
                            value:
                                club.dispersionText
                        )


                        Divider()


                        MetricRow(
                            title: "95% Miss Range",
                            value:
                                club.p95LateralText
                        )

                    }

                }



                // MARK: AI Insight

                InfoCard(
                    title: "AI Coach"
                ) {


                    Text(

"""
Your \(club.name) average is \(club.averageDistanceText).

Your average lateral result is \(club.averageLateralText).
Your normal dispersion is \(club.dispersionText).

The biggest improvement opportunity is reducing your largest misses.
"""

                    )
                    .fixedSize(
                        horizontal: false,
                        vertical: true
                    )

                }


            }
            .padding(40)

        }
        .background(
            Color(
                nsColor:
                    .windowBackgroundColor
            )
        )

    }

}
