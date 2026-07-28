import SwiftUI

struct CourseDetailView: View {

    let course: Course

    private let holes = Array(1...18)

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {

                // MARK: Header

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.small
                ) {

                    Text(course.name)
                        .font(Design.Font.pageTitle)
                        .bold()

                    Text("\(course.roundsPlayed) rounds played")
                        .font(Design.Font.caption)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                }

                // MARK: Holes

                InfoCard(
                    title: "Holes"
                ) {

                    VStack(
                        spacing: 0
                    ) {

                        ForEach(holes, id: \.self) { hole in

                            NavigationLink {

                                // Next step
                                HoleDetailView(
                                    course: course,
                                    hole: hole
                                )

                            } label: {

                                HStack {

                                    Image(systemName: "mappin.and.ellipse")

                                    Text("Hole \(hole)")

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(
                                            Design.Color.tertiaryText
                                        )

                                }
                                .padding(.vertical, 8)

                            }
                            .buttonStyle(.plain)

                            if hole != holes.last {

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

    }

}

struct CourseDetailView_Previews: PreviewProvider {

    static var previews: some View {

        CourseDetailView(
            course: Course(
                name: "Amelisweerd",
                roundsPlayed: 18
            )
        )

    }

}
