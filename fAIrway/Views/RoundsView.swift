import SwiftUI

struct RoundsView: View {

    @EnvironmentObject
    private var appModel: AppModel

    private var eighteenHoleRounds: [RoundSummary] {

        appModel.rounds.filter {

            $0.isEighteenHole

        }

    }

    private var nineHoleRounds: [RoundSummary] {

        appModel.rounds.filter {

            $0.isNineHole

        }

    }

    var body: some View {

        if !appModel.hasSyncedData {

            NoDataView()

        } else {

        NavigationStack {

            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {

                // MARK: - Header

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.small
                ) {

                    Text("Rounds")
                        .font(
                            Design.Font.pageTitle
                        )
                        .bold()

                    Text(
                        "\(appModel.rounds.count) rounds • " +
                        "\(eighteenHoleRounds.count) full • " +
                        "\(nineHoleRounds.count) nine-hole"
                    )
                    .font(
                        Design.Font.caption
                    )
                    .foregroundColor(
                        Design.Color.secondaryText
                    )

                }

                // MARK: - Columns

                HStack(
                    alignment: .top,
                    spacing: Design.Spacing.large
                ) {

                    roundsCard(

                        title: "18 Hole Rounds",

                        rounds: eighteenHoleRounds

                    )

                    roundsCard(

                        title: "9 Hole Rounds",

                        rounds: nineHoleRounds

                    )

                }

                Spacer()

            }
            .padding(
                Design.Spacing.xLarge
            )
            .navigationTitle(
                "Rounds"
            )

        }

        }

    }

    // MARK: - Round Card

    @ViewBuilder
    private func roundsCard(
        title: String,
        rounds: [RoundSummary]
    ) -> some View {

        InfoCard(
            title: "\(title) (\(rounds.count))"
        ) {

            ScrollView {

                LazyVStack(
                    spacing: 0
                ) {

                    ForEach(
                        rounds
                    ) { round in

                        NavigationLink {

                            RoundDetailView(
                                round: round
                            )

                        } label: {

                            RoundRow(
                                round: round
                            )

                        }
                        .buttonStyle(
                            .plain
                        )

                        if round.id != rounds.last?.id {

                            Divider()

                        }

                    }

                }

            }
            .frame(
                maxHeight: 700
            )

        }

    }

}

struct RoundsView_Previews: PreviewProvider {

    static var previews: some View {

        RoundsView()
            .environmentObject(
                AppModel()
            )

    }

}

