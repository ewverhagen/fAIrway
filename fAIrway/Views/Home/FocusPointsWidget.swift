import SwiftUI

struct FocusPointsWidget: View {

    @EnvironmentObject
    private var appModel: AppModel


    var body: some View {

        DashboardCard(
            title: "Focus Points"
        ) {

            VStack(
                alignment: .leading,
                spacing: Design.Widget.contentSpacing
            ) {

                // MARK: - Performance Trends

                trendRow(
                    title: "Score",
                    value: appModel.performance.scoreTrend,
                    suffix: "",
                    higherIsBetter: false
                )

                trendRow(
                    title: "GIR",
                    value: appModel.performance.girTrend,
                    suffix: "%",
                    higherIsBetter: true
                )

                trendRow(
                    title: "Putts",
                    value: appModel.performance.puttsPerHoleTrend,
                    suffix: "",
                    higherIsBetter: false
                )


                Divider()


                // MARK: - Areas Requiring Attention

                Text("Needs Attention")
                    .font(
                        Design.Font.caption
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )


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

            }

        }

    }


    // MARK: - Trend Row

    private func trendRow(
        title: String,
        value: Double,
        suffix: String,
        higherIsBetter: Bool
    ) -> some View {

        HStack {

            Text(title)

            Spacer()

            Text(
                trendText(
                    value: value,
                    suffix: suffix
                )
            )
            .foregroundColor(
                trendColor(
                    value: value,
                    higherIsBetter: higherIsBetter
                )
            )
            .monospacedDigit()

        }

    }


    private func trendText(
        value: Double,
        suffix: String
    ) -> String {

        let arrow: String

        if value > 0 {

            arrow = "↑"

        } else if value < 0 {

            arrow = "↓"

        } else {

            arrow = "→"

        }

        return "\(arrow) \(String(format: "%.1f", abs(value)))\(suffix)"

    }


    private func trendColor(
        value: Double,
        higherIsBetter: Bool
    ) -> Color {

        if value == 0 {

            return Design.Color.secondaryText

        }


        if higherIsBetter {

            return value > 0
            ? Design.Color.positive
            : Design.Color.negative

        }


        return value < 0
        ? Design.Color.positive
        : Design.Color.negative

    }


    // MARK: - Focus Row

    private func focusRow(
        title: String,
        status: String
    ) -> some View {

        let appearance: (Color, String)


        switch status.lowercased() {

        case "strong":

            appearance = (
                Design.Color.positive,
                "Strong"
            )


        case "stable":

            appearance = (
                Design.Color.warning,
                "Stable"
            )


        default:

            appearance = (
                Design.Color.negative,
                "Focus"
            )

        }


        return HStack {

            Circle()
                .fill(
                    appearance.0
                )
                .frame(
                    width: Design.Icon.statusDot,
                    height: Design.Icon.statusDot
                )


            Text(title)


            Spacer()


            Text(
                appearance.1
            )
            .foregroundColor(
                appearance.0
            )

        }

    }

}


struct FocusPointsWidget_Previews: PreviewProvider {

    static var previews: some View {

        FocusPointsWidget()
            .environmentObject(
                AppModel()
            )
            .padding()

    }

}
