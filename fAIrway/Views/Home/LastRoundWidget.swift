import SwiftUI

struct LastRoundWidget: View {

    @EnvironmentObject
    private var appModel: AppModel

    private var holes: [HoleDetail] {

        appModel.lastRoundDetail.holes

    }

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

    var body: some View {

        DashboardCard(
            title: "Last Round"
        ) {

            VStack(
                alignment: .leading,
                spacing: Design.Widget.sectionSpacing
            ) {

                Text(
                    appModel.dashboard.lastRoundScoreText
                )
                .font(
                    Design.Font.heroMetric
                )

                VStack(
                    alignment: .leading,
                    spacing: Design.Widget.headerSpacing
                ) {

                    Text(
                        appModel.dashboard.lastCourse
                    )
                    .font(
                        Design.Font.widgetTitle
                    )

                    Text(
                        appModel.dashboard.lastUpdatedText
                    )
                    .font(
                        Design.Font.caption
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )

                }

                Divider()

                HStack(
                    alignment: .top,
                    spacing: Design.Layout.cardSpacing
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Widget.rowSpacing
                    ) {

                        statRow(
                            title: "Birdies",
                            value: birdies,
                            color: Design.Color.info
                        )

                        statRow(
                            title: "Pars",
                            value: pars,
                            color: Design.Color.positive
                        )

                        statRow(
                            title: "Bogeys",
                            value: bogeys,
                            color: Design.Color.neutral
                        )

                        statRow(
                            title: "Double+",
                            value: doubles,
                            color: Design.Color.negative
                        )

                    }

                    VStack(
                        alignment: .leading,
                        spacing: Design.Widget.rowSpacing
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
