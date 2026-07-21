import SwiftUI

struct PerformanceWidget: View {

    @EnvironmentObject
    private var appModel: AppModel

    var body: some View {

        DashboardCard(
            title: "Strokes Gained / Lost"
        ) {

            VStack(
                spacing: Design.Widget.sectionSpacing
            ) {

                HStack {

                    Spacer()

                    Text("Last Round")
                        .font(Design.Font.sectionTitle)
                        .frame(
                            width: Design.Performance.columnWidth
                        )

                    Text("Last 5")
                        .font(Design.Font.sectionTitle)
                        .frame(
                            width: Design.Performance.columnWidth
                        )

                    Text("Last 10")
                        .font(Design.Font.sectionTitle)
                        .frame(
                            width: Design.Performance.columnWidth
                        )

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

    // MARK: - Row

    @ViewBuilder
    private func performanceRow(

        title: String,

        last: Double,

        recent: Double,

        overall: Double

    ) -> some View {

        HStack {

            Text(title)
                .frame(
                    width: 110,
                    alignment: .leading
                )
                .lineLimit(1)

            Spacer()

            Text(
                performanceValue(last)
            )
            .foregroundColor(
                performanceColor(last)
            )
            .monospacedDigit()
            .frame(
                width: Design.Performance.columnWidth
            )

            Text(
                performanceValue(recent)
            )
            .foregroundColor(
                performanceColor(recent)
            )
            .monospacedDigit()
            .frame(
                width: Design.Performance.columnWidth
            )

            Text(
                performanceValue(overall)
            )
            .foregroundColor(
                performanceColor(overall)
            )
            .monospacedDigit()
            .frame(
                width: Design.Performance.columnWidth
            )

        }

    }

    // MARK: - Helpers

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
            return Design.Color.positive
        }

        if value < 0 {
            return Design.Color.negative
        }

        return Design.Color.secondaryText

    }

}

struct PerformanceWidget_Previews: PreviewProvider {

    static var previews: some View {

        PerformanceWidget()
            .environmentObject(
                AppModel()
            )
            .padding()

    }

}
