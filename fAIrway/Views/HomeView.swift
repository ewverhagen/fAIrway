import SwiftUI

struct HomeView: View {
    
    @EnvironmentObject
    private var appModel: AppModel
    
    @State
    private var lastRoundDetail: RoundDetail?
    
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

                spacing: 36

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

                VStack(

                    spacing: 36

                ) {

                    // Top Row

                    HStack(

                        alignment: .top,

                        spacing: 32

                    ) {

                        scoreCard()
                            .frame(
                                maxWidth: .infinity
                            )

                        lastRoundCard()
                            .frame(
                                maxWidth: .infinity
                            )

                    }

                    // Centre

                    HStack {

                        Spacer()

                        performanceIndexCard()
                            .frame(
                                width: 620
                            )

                        Spacer()

                    }

                    // Bottom Row

                    HStack(

                        alignment: .top,

                        spacing: 32

                    ) {

                        trendsCard()
                            .frame(
                                maxWidth: .infinity
                            )

                        focusPointsCard()
                            .frame(
                                maxWidth: .infinity
                            )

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
        .task {

            guard let latestRound = appModel.rounds.first else {
                return
            }

            lastRoundDetail = appModel.roundDetail(
                for: latestRound.id
            )

        }

    }
        
    
    // MARK: - Cards

    @ViewBuilder
    private func scoreCard() -> some View {

        InfoCard(
            title: "Last Round Details"
        ) {

            VStack(
                spacing: 0
            ) {

                MetricRow(
                    title: "Driver",
                    value: "\(Int(appModel.performance.lastRoundDriverDistance)) m"
                )

                Divider()

                MetricRow(
                    title: "GIR",
                    value: String(
                        format: "%.1f%%",
                        appModel.performance.lastRoundGir
                    )
                )

                Divider()

                MetricRow(
                    title: "Greens Reached",
                    value: String(
                        format: "%.1f%%",
                        appModel.performance.lastRoundGreenReached
                    )
                )

                Divider()

                MetricRow(
                    title: "Putts / hole",
                    value: String(
                        format: "%.2f",
                        appModel.performance.lastRoundPutts
                    )
                )

            }

        }

    }



    @ViewBuilder
    private func lastRoundCard() -> some View {

        let holes = lastRoundDetail?.holes ?? []

        let birdies = holes.filter {
            $0.score <= $0.par - 1
        }.count

        let pars = holes.filter {
            $0.score == $0.par
        }.count

        let bogeys = holes.filter {
            $0.score == $0.par + 1
        }.count

        let doublePlus = holes.filter {
            $0.score >= $0.par + 2
        }.count

        let onePutts = holes.filter {
            $0.putts == 1
        }.count

        let twoPutts = holes.filter {
            $0.putts == 2
        }.count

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
                Divider()

                HStack(

                    alignment: .top,

                    spacing: 32

                ) {

                    VStack(

                        alignment: .leading,

                        spacing: 8

                    ) {

                        statRow(
                            title: "Birdies",
                            value: birdies,
                            color: .blue
                        )

                        statRow(
                            title: "Pars",
                            value: pars,
                            color: .green
                        )

                        statRow(
                            title: "Bogeys",
                            value: bogeys,
                            color: .orange
                        )

                        statRow(
                            title: "Double+",
                            value: doublePlus,
                            color: .red
                        )

                    }

                    VStack(

                        alignment: .leading,

                        spacing: 8

                    ) {

                        statRow(
                            title: "1 Putts",
                            value: onePutts
                        )

                        statRow(
                            title: "2 Putts",
                            value: twoPutts
                        )

                    }

                }
            }
            
        }
        
    }

    @ViewBuilder
    private func statRow(
        title: String,
        value: Int,
        color: Color = .primary
    ) -> some View {

        HStack {

            Text(title)
                .foregroundColor(color)

            Spacer()

            Text("\(value)")
                .fontWeight(.semibold)

        }

    }

    @ViewBuilder
    private func performanceIndexCard() -> some View {

        InfoCard(
            title: "Strokes Gained / Lost"
        ) {

            VStack(

                spacing: 18

            ) {

                HStack {

                    Spacer()

                    Text("Last Round")
                        .font(.headline)
                        .frame(width: 80)

                    Text("Last 5 Rounds")
                        .font(.headline)
                        .frame(width: 80)

                    Text("Last 10 Rounds")
                        .font(.headline)
                        .frame(width: 80)

                }

                Divider()

                performanceRow(

                    title: "Tee Game",

                    last: appModel.performanceIndex.lastRound.teeGame,

                    recent: appModel.performanceIndex.recent.teeGame,

                    overall: appModel.performanceIndex.overall.teeGame

                )

                Divider()

                performanceRow(

                    title: "Approach",

                    last: appModel.performanceIndex.lastRound.approach,

                    recent: appModel.performanceIndex.recent.approach,

                    overall: appModel.performanceIndex.overall.approach

                )

                Divider()

                performanceRow(

                    title: "Putting",

                    last: appModel.performanceIndex.lastRound.putting,

                    recent: appModel.performanceIndex.recent.putting,

                    overall: appModel.performanceIndex.overall.putting

                )

            }

        }

    }
    @ViewBuilder
    private func trendsCard() -> some View {

        InfoCard(
            title: "Last 5 Rounds"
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



    @ViewBuilder
    private func focusPointsCard() -> some View {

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

                    title: "Approach",

                    status: appModel.insights.approach.status

                )

                focusRow(

                    title: "Putting",

                    status: appModel.insights.putting.status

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

    }



    @ViewBuilder
    private func performanceRow(

        title: String,

        last: Double,

        recent: Double,

        overall: Double

    ) -> some View {

        HStack {

            Text(title)

            Spacer()

            Text(
                performanceValue(last)
            )
            .foregroundColor(
                performanceColor(last)
            )
            .monospacedDigit()
            .frame(width: 80)

            Text(
                performanceValue(recent)
            )
            .foregroundColor(
                performanceColor(recent)
            )
            .monospacedDigit()
            .frame(width: 80)

            Text(
                performanceValue(overall)
            )
            .foregroundColor(
                performanceColor(overall)
            )
            .monospacedDigit()
            .frame(width: 80)

        }

    }



    private func performanceValue(
        _ value: Double
    ) -> String {

        String(
            format: "%+.2f",
            value
        )

    }



    private func performanceColor(
        _ value: Double
    ) -> Color {

        if value > 0 {

            return .green

        }

        if value < 0 {

            return .red

        }

        return .secondary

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

        return

            "\(arrow) \(String(format: "%.1f", abs(value)))\(suffix)"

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
