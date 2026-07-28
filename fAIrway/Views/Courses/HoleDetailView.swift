import SwiftUI

struct HoleDetailView: View {

    let course: Course
    let hole: Int

    @Environment(\.dismiss)
    private var dismiss

    @EnvironmentObject
    private var appModel: AppModel

    @State
    private var shots: [ShotDetail] = []

    @State
    private var isLoadingShots = true

    var body: some View {

        ScrollView {

            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {

                // MARK: Back

                Button {

                    dismiss()

                } label: {

                    Label(
                        "Back",
                        systemImage: "chevron.left"
                    )

                }
                .buttonStyle(.plain)

                // MARK: Header

                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.small
                ) {

                    Text(course.name)
                        .font(Design.Font.pageTitle)
                        .bold()

                    Text("Hole \(hole)")
                        .font(Design.Font.subtitle)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )

                }

                // MARK: Shot Positions

                InfoCard(
                    title: "Shot Positions"
                ) {

                    if isLoadingShots {

                        Text("Loading shots…")
                            .foregroundColor(
                                Design.Color.secondaryText
                            )
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )

                    } else if shots.isEmpty {

                        Text("No shot coordinates available.")
                            .foregroundColor(
                                Design.Color.secondaryText
                            )
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading
                            )

                    } else {

                        VStack(alignment: .leading, spacing: Design.Spacing.small) {

                            HoleMapView(hole: hole, shots: shots)
                                .frame(height: 420)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: Design.Radius.small)
                                )

                            HStack(spacing: Design.Spacing.medium) {

                                legend(color: Design.Color.positive, label: "Good shot")
                                legend(color: Design.Color.negative, label: "Missed shot")
                                legend(color: Design.Color.focus, label: "Tee")

                            }
                            .font(Design.Font.footnote)
                            .foregroundColor(Design.Color.secondaryText)

                        }

                    }

                }

            }
            .padding(
                Design.Spacing.xLarge
            )

        }
        .task(id: hole) {

            isLoadingShots = true

            shots = await appModel.shotsAsync(
                course: course.name,
                hole: hole
            )

            isLoadingShots = false

        }

    }

    private func legend(color: Color, label: String) -> some View {

        HStack(spacing: 6) {

            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text(label)

        }

    }

}


struct HoleDetailView_Previews: PreviewProvider {

    static var previews: some View {

        HoleDetailView(
            course: Course(
                name: "Amelisweerd",
                roundsPlayed: 18
            ),
            hole: 1
        )

    }

}


