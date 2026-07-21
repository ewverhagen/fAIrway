import SwiftUI

struct LastFiveRoundsWidget: View {

    @EnvironmentObject
    private var appModel: AppModel


    private var recentRounds: [RoundSummary] {

        Array(
            appModel.rounds.prefix(5)
        )

    }


    var body: some View {

        DashboardCard(
            title: "Last 5 Rounds"
        ) {

            VStack(
                spacing: Design.Widget.rowSpacing
            ) {

                ForEach(
                    recentRounds
                ) { round in

                    roundRow(
                        round
                    )

                    if round.id != recentRounds.last?.id {

                        Divider()

                    }

                }

            }

        }

    }


    // MARK: - Round Row

    private func roundRow(
        _ round: RoundSummary
    ) -> some View {

        HStack {

            Text(
                formattedDate(
                    round.date
                )
            )
            .font(
                Design.Font.caption
            )
            .foregroundColor(
                Design.Color.secondaryText
            )
            .frame(
                width: 70,
                alignment: .leading
            )


            Text(
                round.course
            )
            .font(
                Design.Font.body
            )


            Spacer()


            Text(
                "\(round.score)"
            )
            .font(
                Design.Font.monospaced
            )
            .fontWeight(
                .semibold
            )
            .monospacedDigit()

        }
        .padding(.vertical,
                 Design.Spacing.xSmall)

    }


    // MARK: - Date Formatting

    private func formattedDate(
        _ date: Date
    ) -> String {

        let formatter = DateFormatter()

        formatter.dateFormat = "d MMM"

        return formatter.string(
            from: date
        )

    }

}


struct LastFiveRoundsWidget_Previews: PreviewProvider {

    static var previews: some View {

        LastFiveRoundsWidget()
            .environmentObject(
                AppModel()
            )
            .padding()

    }

}
