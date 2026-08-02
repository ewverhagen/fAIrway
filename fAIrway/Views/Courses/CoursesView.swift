import SwiftUI

struct Course: Identifiable, Hashable {

    let id = UUID()

    let name: String

    let roundsPlayed: Int

}

struct CoursesView: View {

    @EnvironmentObject
    private var appModel: AppModel

    var body: some View {

        if !appModel.hasSyncedData {

            NoDataView()

        } else {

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

                    Text("Courses")
                        .font(Design.Font.pageTitle)
                        .bold()

                    Text("Explore your historical performance on every course you've played.")
                        .font(Design.Font.caption)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                }

                // MARK: Course History

                InfoCard(
                    title: "Course History"
                ) {

                    VStack(
                        spacing: 0
                    ) {

                        ForEach(appModel.courses) { course in

                            NavigationLink {

                                CourseDetailView(course: course)

                            } label: {

                                HStack {

                                    Image(systemName: "flag")
                                        .foregroundColor(.accentColor)

                                    Text(course.name)

                                    Spacer()

                                    Text("\(course.roundsPlayed)")
                                        .foregroundColor(
                                            Design.Color.secondaryText
                                        )

                                    Text(
                                        course.roundsPlayed == 1
                                        ? "round"
                                        : "rounds"
                                    )
                                    .foregroundColor(
                                        Design.Color.secondaryText
                                    )

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(
                                            Design.Color.tertiaryText
                                        )

                                }
                                .padding(.vertical, 8)

                            }
                            .buttonStyle(.plain)

                            if course.id != appModel.courses.last?.id {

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

}

struct CoursesView_Previews: PreviewProvider {

    static var previews: some View {

        CoursesView()

    }

}

