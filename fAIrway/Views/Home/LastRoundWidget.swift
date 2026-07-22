import SwiftUI

struct LastRoundWidget: View {

    @EnvironmentObject
    private var appModel: AppModel

    // MARK: - Data

    private var latestRound: RoundSummary? {

        appModel.rounds.first

    }

    private var holes: [HoleDetail] {

        appModel.lastRoundDetail.holes

    }

    // MARK: - Scoring

    private var birdies: Int {

        holes.filter {
            $0.score <= $0.par - 1
        }.count

    }

    private var pars: Int {

        holes.filter {
            $0.score == $0.par
        }.count

    }

    private var bogeys: Int {

        holes.filter {
            $0.score == $0.par + 1
        }.count

    }

    private var doubles: Int {

        holes.filter {
            $0.score >= $0.par + 2
        }.count

    }

    // MARK: - Putting

    private var onePutts: Int {

        holes.filter {
            $0.putts == 1
        }.count

    }

    private var twoPutts: Int {

        holes.filter {
            $0.putts == 2
        }.count

    }

    // MARK: - Performance

    private var scoreRelativeToPar: String {

        let difference =
            appModel.lastRoundDetail.score -
            appModel.lastRoundDetail.par

        if difference == 0 {

            return "E"

        }

        if difference > 0 {

            return "+\(difference)"

        }

        return "\(difference)"

    }

    // MARK: - View

    var body: some View {

        DashboardCard(
            title: "Last Round"
        ) {

            VStack(
                alignment: .leading,
                spacing: Design.Widget.sectionSpacing
            ) {

                if let round = latestRound {
                    
                    HStack(alignment: .top) {
                        
                        // Fixed score column
                        
                        VStack {
                            
                            Text("\(round.score)")
                                .font(Design.Font.heroMetric)
                            
                            Text(round.course)
                                .font(Design.Font.widgetTitle)
                            
                            Text(formattedDate(round.date))
                                .font(Design.Font.caption)
                            
                        }
                        .frame(width: 220)
                        
                        Divider()
                        
                        // Executive Summary
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            Text("Executive Summary")
                                .font(.headline)
                            
                            Divider()
                            
                            Text(appModel.insight.headline)
                                .font(.title3.weight(.semibold))
                            
                            Text(appModel.insight.summary)
                                .font(.body)
                                .fixedSize(horizontal: false,
                                           vertical: true)
                            
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        
                    }
                }
                
                Divider()
                HStack(
                    alignment: .top,
                    spacing: Design.Layout.cardSpacing
                ) {

                    // MARK: - Scoring

                    VStack(
                        alignment: .leading,
                        spacing: Design.Widget.rowSpacing
                    ) {

                        Text("Scoring")
                            .font(
                                Design.Font.widgetTitle
                            )

                        detailRow(
                            title: "Birdies",
                            value: "\(birdies)",
                            color: Design.Color.info
                        )

                        detailRow(
                            title: "Pars",
                            value: "\(pars)",
                            color: Design.Color.positive
                        )

                        detailRow(
                            title: "Bogeys",
                            value: "\(bogeys)",
                            color: Design.Color.neutral
                        )

                        detailRow(
                            title: "Double+",
                            value: "\(doubles)",
                            color: Design.Color.negative
                        )

                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    Divider()
                        .frame(height: 150)
                    
                    // MARK: - Putting

                    VStack(
                        alignment: .leading,
                        spacing: Design.Widget.rowSpacing
                    ) {

                        Text("Putting")
                            .font(
                                Design.Font.widgetTitle
                            )

                        detailRow(
                            title: "1 Putts",
                            value: "\(onePutts)"
                        )

                        detailRow(
                            title: "2 Putts",
                            value: "\(twoPutts)"
                        )

                        detailRow(
                            title: "Total Putts",
                            value: "\(appModel.lastRoundDetail.putts)"
                        )

                        detailRow(
                            title: "Putts / Hole",
                            value: String(
                                format: "%.2f",
                                appModel.performance.lastRoundPutts
                            )
                        )

                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )
                    Divider()
                        .frame(height: 150)
                    
                    // MARK: - Performance

                    VStack(
                        alignment: .leading,
                        spacing: Design.Widget.rowSpacing
                    ) {

                        Text("Performance")
                            .font(
                                Design.Font.widgetTitle
                            )

                        detailRow(
                            title: "vs Par",
                            value: scoreRelativeToPar
                        )

                        detailRow(
                            title: "Driver Distance",
                            value: "\(Int(appModel.performance.lastRoundDriverDistance)) m"
                        )

                        detailRow(
                            title: "GIR",
                            value: String(
                                format: "%.1f%%",
                                appModel.performance.lastRoundGir
                            )
                        )

                        detailRow(
                            title: "Greens Reached",
                            value: String(
                                format: "%.1f%%",
                                appModel.performance.lastRoundGreenReached
                            )
                        )

                    }
                    .frame(
                        maxWidth: .infinity,
                        alignment: .leading
                    )

                }

            }

        }

    }

    // MARK: - Helpers

    private func formattedDate(
        _ date: Date
    ) -> String {

        let formatter = DateFormatter()

        formatter.dateFormat = "d MMM"

        return formatter.string(
            from: date
        )

    }

    private func detailRow(
        title: String,
        value: String,
        color: Color = .primary
    ) -> some View {

        HStack {

            Text(title)
                .foregroundColor(color)

            Spacer()

            Text(value)
                .font(
                    Design.Font.monospaced
                )
                .fontWeight(
                    .semibold
                )

        }
        .padding(
            .vertical,
            Design.Spacing.xSmall
        )

    }

}

struct LastRoundWidget_Previews: PreviewProvider {

    static var previews: some View {

        LastRoundWidget()
            .environmentObject(
                AppModel()
            )
            .padding()

    }

}
