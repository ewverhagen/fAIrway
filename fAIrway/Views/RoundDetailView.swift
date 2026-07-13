import SwiftUI


struct RoundDetailView: View {


    let round: RoundSummary


    @EnvironmentObject
    private var appModel: AppModel


    @State private var detail: RoundDetail?



    var body: some View {


        ScrollView {


            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {


                // MARK: Header

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.small
                ) {


                    Text(round.course)
                        .font(
                            Design.Font.pageTitle
                        )
                        .bold()


                    Text(round.dateText)
                        .font(
                            Design.Font.caption
                        )
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                }



                // MARK: - Summary

                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20)
                    ],
                    spacing: 24
                ) {


                    // MARK: Score Summary

                    InfoCard(
                        title: "Score"
                    ) {


                        VStack(
                            spacing: 0
                        ) {


                            Text(
                                detail?.scoreText ?? "-"
                            )
                            .font(
                                .system(
                                    size: 40,
                                    weight: .bold
                                )
                            )
                            .padding(
                                .bottom,
                                8
                            )



                            MetricRow(
                                title: "Par",
                                value:
                                    detail?.parText ?? "-"
                            )


                            Divider()


                            MetricRow(
                                title: "Putts",
                                value:
                                    detail?.puttsText ?? "-"
                            )

                        }

                    }

                    // MARK: Approach

                    InfoCard(
                        title: "Approach"
                    ) {

                        VStack(
                            spacing: 0
                        ) {


                            MetricRow(
                                title: "GIR",
                                value:
                                    detail?.girText ?? "-"
                            )


                            Divider()


                            MetricRow(
                                title: "Green reached",
                                value:
                                    detail?.greenReachedText ?? "-"
                            )

                        }

                    }

                    // MARK: Front / Back 9

                    InfoCard(
                        title: "Nine Breakdown"
                    ) {


                        VStack(
                            spacing: 12
                        ) {


                            HStack {

                                Spacer()


                                Text("Front 9")
                                    .frame(
                                        width: 70
                                    )


                                Text("Back 9")
                                    .frame(
                                        width: 70
                                    )

                            }
                            .font(.caption)
                            .foregroundColor(
                                Design.Color.secondaryText
                            )



                            Divider()



                            HStack {

                                Text("Score")


                                Spacer()


                                Text(
                                    detail?.frontNineScoreText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )


                                Text(
                                    detail?.backNineScoreText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )

                            }



                            Divider()



                            HStack {

                                Text("Putts")


                                Spacer()


                                Text(
                                    detail?.frontNinePuttsText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )


                                Text(
                                    detail?.backNinePuttsText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )

                            }

                        }

                    }

                }



                // MARK: Scorecard

                InfoCard(
                    title: "Scorecard"
                ) {


                    VStack(
                        spacing: 0
                    ) {


                        HStack {

                            Text("Hole")
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )


                            Text("Par")
                                .frame(
                                    width: 50,
                                    alignment: .center
                                )


                            Text("Score")
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )


                            Text("Putts")
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )

                        }
                        .font(.caption)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )
                        .padding(.vertical, 8)



                        Divider()



                        ForEach(
                            detail?.holes ?? []
                        ) { hole in


                            HStack {


                                Text(
                                    "\(hole.hole)"
                                )
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )


                                Text(
                                    "\(hole.par)"
                                )
                                .foregroundColor(
                                    Design.Color.secondaryText
                                )
                                .frame(
                                    width: 50,
                                    alignment: .center
                                )


                                Text(
                                    "\(hole.score)"
                                )
                                .foregroundColor(

                                    hole.score <= hole.par - 1
                                    ? .blue

                                    : hole.score == hole.par
                                        ? .green

                                        : hole.score == hole.par + 1
                                            ? .orange

                                            : .red

                                )
                                .fontWeight(

                                    hole.score == hole.par
                                    ? .regular
                                    : .semibold

                                )
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )


                                Text(
                                    "\(hole.putts)"
                                )
                                .foregroundColor(

                                    hole.putts == 1
                                    ? .green

                                    : hole.putts >= 3
                                        ? .red
                                        : .primary

                                )
                                .fontWeight(

                                    hole.putts == 2
                                    ? .regular
                                    : .semibold

                                )
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )

                            }
                            .padding(.vertical, 6)



                            if hole.id != detail?.holes.last?.id {

                                Divider()

                            }

                        }

                    }

                }

            }
            .padding(
                Design.Spacing.xLarge
            )

        }
        .task {

            detail = appModel.roundDetail(
                for: round.id
            )

        }
        .background(
            Color(
                nsColor: .windowBackgroundColor
            )
        )

    }

}
