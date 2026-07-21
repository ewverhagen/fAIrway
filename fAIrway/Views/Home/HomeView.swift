import SwiftUI

struct HomeView: View {

    @EnvironmentObject
    private var appModel: AppModel

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: Design.Layout.sectionSpacing
            ) {

                // MARK: - Header

                HStack(
                    alignment: .top
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.small
                    ) {

                        Text("fAIrway")
                            .font(
                                Design.Font.appTitle
                            )

                        Text(
                            "Golf Intelligence Dashboard"
                        )
                        .font(
                            Design.Font.subtitle
                        )
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                        Text(
                            "Handicap 20.9 • \(appModel.dashboard.roundsPlayedText) Rounds"
                        )
                        .font(
                            Design.Font.headerInfo
                        )
                        .foregroundColor(
                            Design.Color.focus
                        )

                    }

                    Spacer()

                    VStack(
                        alignment: .trailing,
                        spacing: Design.Widget.headerSpacing
                    ) {

                        Text(
                            Date(),
                            style: .date
                        )
                        .font(
                            Design.Font.headerInfo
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

                }

                // MARK: - Top Row

                HStack(
                    alignment: .top,
                    spacing: Design.Layout.cardSpacing
                ) {

                    LastRoundWidget()

                    LastRoundDetailsWidget()

                }

                // MARK: - Bottom Row

                HStack(
                    alignment: .top,
                    spacing: Design.Layout.cardSpacing
                ) {

                    LastFiveRoundsWidget()
                        .frame(maxWidth: .infinity)

                    PerformanceWidget()
                        .frame(
                            maxWidth: .infinity
                        )

                    FocusPointsWidget()
                        .frame(maxWidth: .infinity)

                }

            }
            .padding(
                Design.Layout.pagePadding
            )
            .frame(
                maxWidth: Design.Layout.maxWidth,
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

struct HomeView_Previews: PreviewProvider {

    static var previews: some View {

        HomeView()
            .environmentObject(
                AppModel()
            )

    }

}
