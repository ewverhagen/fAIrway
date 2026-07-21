import SwiftUI

struct LastRoundDetailsWidget: View {

    @EnvironmentObject
    private var appModel: AppModel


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


    var body: some View {

        DashboardCard(
            title: "Last Round Details"
        ) {

            VStack(
                spacing: Design.Spacing.small
            ) {
            
                
                detailRow(
                    title: "Score",
                    value:
                        "\(appModel.lastRoundDetail.score) (\(scoreRelativeToPar))"
                )

                Divider()

                detailRow(
                    title: "Driver",
                    value:
                        "\(Int(appModel.performance.lastRoundDriverDistance)) m"
                )

                Divider()

                detailRow(
                    title: "GIR",
                    value:
                        String(
                            format: "%.1f%%",
                            appModel.performance.lastRoundGir
                        )
                )

                Divider()

                detailRow(
                    title: "Greens Reached",
                    value:
                        String(
                            format: "%.1f%%",
                            appModel.performance.lastRoundGreenReached
                        )
                )

                Divider()

                detailRow(
                    title: "Total Putts",
                    value:
                        "\(appModel.lastRoundDetail.putts)"
                )

                detailRow(
                    title: "Putts / Hole",
                    value:
                        String(
                            format: "%.2f",
                            appModel.performance.lastRoundPutts
                        )
                )

            }

        }

    }


    // MARK: - Row

    private func detailRow(
        title: String,
        value: String
    ) -> some View {

        HStack {

            Text(title)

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


struct LastRoundDetailsWidget_Previews: PreviewProvider {

    static var previews: some View {

        LastRoundDetailsWidget()
            .environmentObject(
                AppModel()
            )
            .padding()

    }

}
