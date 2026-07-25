import SwiftUI

struct ClubsView: View {

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var expandedClub: String?

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.large
                ) {

                    // MARK: Header

                    VStack(
                        alignment: .leading,
                        spacing: 2
                    ) {

                        Text("Clubs")
                            .font(Design.Font.pageTitle)
                            .bold()

                        Text("Your golf bag.")
                            .font(Design.Font.caption)
                            .foregroundColor(
                                Design.Color.secondaryText
                            )

                    }

                    // MARK: Club Groups

                    ForEach(
                        groups,
                        id: \.title
                    ) { group in

                        VStack(
                            alignment: .leading,
                            spacing: Design.Spacing.small
                        ) {

                            Label(
                                group.title,
                                systemImage: group.icon
                            )
                            .font(Design.Font.sectionTitle)
                            .foregroundColor(
                                Design.Color.secondaryText
                            )

                            VStack(
                                spacing: 2
                            ) {

                                ForEach(
                                    group.clubs
                                ) { club in

                                    ClubExpandableRow(
                                        club: club,
                                        isExpanded:
                                            expandedClub == club.name
                                    ) {

                                        withAnimation(
                                            .spring(
                                                response: 0.32,
                                                dampingFraction: 0.84
                                            )
                                        ) {

                                            expandedClub =
                                                expandedClub == club.name
                                                ? nil
                                                : club.name

                                        }

                                    }

                                }

                            }
                            .padding(6)
                            .background(
                                Design.Color.cardBackground
                            )
                            .clipShape(
                                RoundedRectangle(
                                    cornerRadius: Design.Radius.card
                                )
                            )

                        }

                    }

                }
                .padding(
                    Design.Spacing.xLarge
                )

            }
            .navigationTitle("Clubs")

        }

    }



    private var groups: [ClubGroup] {


        let clubs =
            appModel.clubs



        return [


            ClubGroup(
                title: "Driver & Woods",
                icon: "figure.golf",
                clubs:
                    clubs.filter {

                        [
                            "Driver",
                            "3 Wood",
                            "5 Wood",
                            "7 Wood"
                        ]
                        .contains($0.name)

                    }
                    .sorted {

                        clubRank($0.name)
                        <
                        clubRank($1.name)

                    }
            ),



            ClubGroup(
                title: "Irons",
                icon: "rectangle.portrait",
                clubs:
                    clubs.filter {

                        $0.name.contains(
                            "Iron"
                        )

                    }
                    .sorted {

                        ironRank($0.name)
                        <
                        ironRank($1.name)

                    }
            ),



            ClubGroup(
                title: "Wedges",
                icon: "triangle",
                clubs:
                    clubs.filter {

                        [
                            "Pitching Wedge",
                            "Gap Wedge",
                            "Sand Wedge",
                            "Lob Wedge"
                        ]
                        .contains($0.name)

                    }
                    .sorted {

                        wedgeRank($0.name)
                        <
                        wedgeRank($1.name)

                    }
            ),



            ClubGroup(
                title: "Putter",
                icon: "flag",
                clubs:
                    clubs.filter {

                        $0.name.contains(
                            "Putter"
                        )

                    }
            )

        ]
        .filter {

            !$0.clubs.isEmpty

        }

    }



    private func clubRank(
        _ name: String
    ) -> Int {

        switch name {

        case "Driver":
            return 0

        case "3 Wood":
            return 1

        case "5 Wood":
            return 2

        case "7 Wood":
            return 3

        default:
            return 99

        }

    }



    private func ironRank(
        _ name: String
    ) -> Int {

        switch name {

        case "5 Iron":
            return 0

        case "6 Iron":
            return 1

        case "7 Iron":
            return 2

        case "8 Iron":
            return 3

        case "9 Iron":
            return 4

        default:
            return 99

        }

    }



    private func wedgeRank(
        _ name: String
    ) -> Int {

        switch name {

        case "Pitching Wedge":
            return 0

        case "Gap Wedge":
            return 1

        case "Sand Wedge":
            return 2

        case "Lob Wedge":
            return 3

        default:
            return 99

        }

    }

}



private struct ClubGroup {

    let title: String

    let icon: String

    let clubs: [ClubSummary]

}



struct ClubsView_Previews: PreviewProvider {


    static var previews: some View {


        NavigationStack {

            ClubsView()

        }
        .environmentObject(
            AppModel()
        )

    }

}
