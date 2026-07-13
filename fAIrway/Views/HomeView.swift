import SwiftUI

struct HomeView: View {

    @EnvironmentObject
    private var appModel: AppModel

    private let columns: [GridItem] = [

        GridItem(
            .flexible(),
            spacing: 24
        ),

        GridItem(
            .flexible(),
            spacing: 24
        )

    ]


    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: 32
            ) {

                // MARK: - Header

                HStack(
                    alignment: .top
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: 8
                    ) {

                        Text("fAIrway")
                            .font(
                                .system(
                                    size: 42,
                                    weight: .bold
                                )
                            )

                        Text(
                            "Golf Intelligence Dashboard"
                        )
                        .font(.title3)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                        Text(
                            "Handicap \(appModel.dashboard.handicapText) • \(appModel.dashboard.roundsPlayedText) Rounds"
                        )
                        .font(.headline)
                        .foregroundColor(
                            .accentColor
                        )

                    }

                    Spacer()

                    VStack(
                        alignment: .trailing,
                        spacing: 6
                    ) {

                        Text(
                            Date(),
                            style: .date
                        )
                        .font(.headline)

                        Text(
                            appModel.dashboard.lastUpdatedText
                        )
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                    }

                }


                // MARK: - Dashboard

                LazyVGrid(

                    columns: columns,

                    alignment: .leading,

                    spacing: 24

                ) {

                    // MARK: Last Round

                    InfoCard(
                        title: "Last Round"
                    ) {

                        VStack(
                            alignment: .leading,
                            spacing: 18
                        ) {

                            Text(
                                appModel.dashboard.lastRoundScoreText
                            )
                            .font(
                                .system(
                                    size: 72,
                                    weight: .bold
                                )
                            )

                            VStack(
                                alignment: .leading,
                                spacing: 6
                            ) {

                                Text(
                                    appModel.dashboard.lastCourse
                                )
                                .font(
                                    .title3.weight(.semibold)
                                )

                                Text(
                                    appModel.dashboard.lastUpdatedText
                                )
                                .foregroundColor(
                                    Design.Color.secondaryText
                                )

                            }

                        }

                    }



                    // MARK: - Focus Points

                    InfoCard(
                        title: "Focus Points"
                    ) {

                        VStack(
                            alignment: .leading,
                            spacing: 16
                        ) {

                            focusRow(

                                title: "Tee Game",

                                status: appModel.insights.teeGame.status

                            )

                            focusRow(

                                title: "Putting",

                                status: appModel.insights.putting.status

                            )

                            focusRow(

                                title: "Approach",

                                status: appModel.insights.approach.status

                            )

                            Divider()

                            Label(

                                "View detailed coaching in Insights",

                                systemImage: "arrow.right.circle"

                            )
                            .foregroundColor(
                                Design.Color.secondaryText
                            )

                        }

                    }
                    
                    // MARK: Current Form

                    InfoCard(
                        title: "Current Form"
                    ) {

                        VStack(
                            spacing: 0
                        ) {

                            MetricRow(
                                title: "Average Score",
                                value: String(
                                    format: "%.1f",
                                    appModel.performance.averageScore
                                )
                            )

                            Divider()

                            MetricRow(
                                title: "Driver",
                                value: "\(Int(appModel.performance.driverDistance)) m"
                            )

                            Divider()

                            MetricRow(
                                title: "GIR",
                                value: String(
                                    format: "%.1f%%",
                                    appModel.performance.gir
                                )
                            )

                            Divider()

                            MetricRow(
                                title: "Putts",
                                value: String(
                                    format: "%.1f",
                                    appModel.performance.puttsPerHole
                                )
                            )

                        }

                    }



                    // MARK: Trends

                    InfoCard(
                        title: "Performance Trends"
                    ) {

                        VStack(
                            spacing: 0
                        ) {

                            MetricRow(
                                title: "Score",
                                value: trendText(
                                    value: appModel.performance.scoreTrend,
                                    suffix: ""
                                ),
                                valueColor: trendColor(
                                    value: appModel.performance.scoreTrend,
                                    higherIsBetter: false
                                )
                            )

                            Divider()

                            MetricRow(
                                title: "GIR",
                                value: trendText(
                                    value: appModel.performance.girTrend,
                                    suffix: "%"
                                ),
                                valueColor: trendColor(
                                    value: appModel.performance.girTrend,
                                    higherIsBetter: true
                                )
                            )

                            Divider()

                            MetricRow(
                                title: "Putts",
                                value: trendText(
                                    value: appModel.performance.puttsPerHoleTrend,
                                    suffix: ""
                                ),
                                valueColor: trendColor(
                                    value: appModel.performance.puttsPerHoleTrend,
                                    higherIsBetter: false
                                )
                            )

                        }

                    }

                }

            }
            .padding(40)
            .frame(
                maxWidth: 1200,
                alignment: .topLeading
            )

        }
        .background(
            Color(
                nsColor: .windowBackgroundColor
            )
        )

    }

    // MARK: - Focus Row

    private func focusRow(

        title: String,

        status: String

    ) -> some View {

        let color: Color
        let label: String

        if status == "strong" {

            color = .green
            label = "Strong"

        } else if status == "stable" {

            color = .yellow
            label = "Stable"

        } else {

            color = .red
            label = "Focus"

        }

        return HStack {

            Circle()
                .fill(color)
                .frame(
                    width: 10,
                    height: 10
                )

            Text(title)

            Spacer()

            Text(label)
                .foregroundColor(color)

        }

    }

    // MARK: - Helpers

    private func trendText(
        value: Double,
        suffix: String
    ) -> String {

        let arrow =
            value < 0
            ? "↓"
            : value > 0
            ? "↑"
            : "→"

        return "\(arrow) \(String(format: "%.1f", abs(value)))\(suffix)"

    }



    private func trendColor(
        value: Double,
        higherIsBetter: Bool
    ) -> Color {

        if value == 0 {

            return .secondary

        }

        if higherIsBetter {

            return value > 0
                ? .green
                : .red

        }

        return value < 0
            ? .green
            : .red

    }

}
