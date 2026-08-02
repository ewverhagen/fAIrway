import SwiftUI


struct InsightsView: View {


    @EnvironmentObject
    private var appModel: AppModel



    var body: some View {


        if !appModel.hasSyncedData {

            NoDataView()

        } else {

        ScrollView {


            HStack(
                alignment: .top,
                spacing: Design.Spacing.large
            ) {


                insightCard(

                    title: "Tee Game",

                    section: appModel.insights.teeGame

                )


                insightCard(

                    title: "Approach",

                    section: appModel.insights.approach

                )


                insightCard(

                    title: "Putting",

                    section: appModel.insights.putting

                )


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

    }


    // MARK: - Card

    @ViewBuilder
    private func insightCard(

        title: String,

        section: InsightSection

    ) -> some View {


        InfoCard(
            title: title
        ) {


            VStack(
                alignment: .leading,
                spacing: 14
            ) {


                Text(section.assessment)


                Divider()


                Label(

                    section.strength,

                    systemImage: "checkmark.circle.fill"

                )


                Label(

                    section.opportunity,

                    systemImage: "target"

                )


                Divider()


                Text("Practice")
                    .font(.headline)


                VStack(
                    alignment: .leading,
                    spacing: 6
                ) {


                    ForEach(
                        section.practice,
                        id: \.self
                    ) { drill in


                        Label(

                            drill,

                            systemImage: "figure.golf"

                        )


                    }


                }


            }


        }


    }


}


struct InsightsView_Previews: PreviewProvider {


    static var previews: some View {


        InsightsView()
            .environmentObject(
                AppModel()
            )


    }


}

