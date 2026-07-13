import SwiftUI


struct Performance: View {


    @EnvironmentObject
    private var appModel: AppModel



    private var performance: PerformanceData {

        appModel.performance

    }



    var body: some View {


        ScrollView {


            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {


                Text("Performance")
                    .font(
                        .largeTitle.bold()
                    )



                // MARK: - Scoring

                InfoCard(
                    title: "Scoring"
                ) {


                    VStack(
                        spacing: 0
                    ) {


                        MetricRow(
                            title: "Average Score",
                            value: String(
                                format: "%.1f",
                                performance.averageScore
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Average vs Par",
                            value: String(
                                format: "+%.1f",
                                performance.averageVsPar
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 3 Average",
                            value: String(
                                format: "%.1f",
                                performance.par3Average
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 4 Average",
                            value: String(
                                format: "%.1f",
                                performance.par4Average
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 5 Average",
                            value: String(
                                format: "%.1f",
                                performance.par5Average
                            )
                        )

                    }

                }



                // MARK: - Current Performance

                HStack(
                    alignment: .top,
                    spacing: Design.Spacing.large
                ) {


                    // MARK: - Approach

                    InfoCard(
                        title: "Approach"
                    ) {

                        VStack(
                            spacing: 0
                        ) {

                            ComparisonHeader()

                            Divider()

                            ComparisonRow(

                                title: "GIR",

                                season: String(
                                    format: "%.1f%%",
                                    performance.gir
                                ),

                                last: String(
                                    format: "%.1f%%",
                                    performance.lastRoundGir
                                )

                            )

                            Divider()

                            ComparisonRow(

                                title: "Greens",

                                season: String(
                                    format: "%.1f%%",
                                    performance.greenReached
                                ),

                                last: String(
                                    format: "%.1f%%",
                                    performance.lastRoundGreenReached
                                )

                            )

                        }

                    }



                    // MARK: - Tee Game

                    InfoCard(
                        title: "Tee Game"
                    ) {

                        VStack(
                            spacing: 0
                        ) {

                            ComparisonHeader()

                            Divider()

                            ComparisonRow(

                                title: "Driver",

                                season: String(
                                    format: "%.1f m",
                                    performance.driverDistance
                                ),

                                last: String(
                                    format: "%.1f m",
                                    performance.lastRoundDriverDistance
                                )

                            )

                        }

                    }



                    // MARK: - Putting

                    InfoCard(
                        title: "Putting"
                    ) {

                        VStack(
                            spacing: 0
                        ) {

                            ComparisonHeader()

                            Divider()

                            ComparisonRow(

                                title: "Putts / Hole",

                                season: String(
                                    format: "%.2f",
                                    performance.puttsPerHole
                                ),

                                last: String(
                                    format: "%.0f",
                                    performance.lastRoundPutts
                                )

                            )

                        }

                    }


                }
                
                // MARK: - Recent Form

                Text("Recent Form")
                    .font(
                        .title2.bold()
                    )


                InfoCard(
                    title: "Last 5 Rounds"
                ) {


                    VStack(
                        spacing: 0
                    ) {


                        MetricRow(
                            title: "Average Score",
                            value: String(
                                format: "%.1f",
                                performance.recentScore
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "GIR",
                            value: String(
                                format: "%.1f%%",
                                performance.recentGir
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Putts / Hole",
                            value: String(
                                format: "%.2f",
                                performance.recentPuttsPerHole
                            )
                        )

                    }

                }


            }
            .padding(32)

        }
        .background(
            Color(
                nsColor:
                    .windowBackgroundColor
            )
        )

    }

}
