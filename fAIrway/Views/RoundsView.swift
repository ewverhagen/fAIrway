import SwiftUI


struct RoundsView: View {


    @EnvironmentObject
    private var appModel: AppModel



    var body: some View {


        NavigationStack {


            ScrollView {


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



                        Text("Your played rounds.")
                            .font(
                                Design.Font.caption
                            )
                            .foregroundColor(
                                Design.Color.secondaryText
                            )

                    }



                    // MARK: - Round List

                    InfoCard(
                        title: "History"
                    ) {


                        VStack(
                            spacing: 0
                        ) {


                            ForEach(
                                appModel.rounds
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



                                if round.id != appModel.rounds.last?.id {

                                    Divider()

                                }

                            }

                        }

                    }

                }
                .padding(
                    Design.Spacing.xLarge
                )

            }
            .navigationTitle(
                "Rounds"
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
