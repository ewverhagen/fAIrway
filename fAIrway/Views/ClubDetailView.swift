import SwiftUI

struct ClubDetailView: View {

    let club: ClubDetail

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: 24
        ) {

            // MARK: Performance

            sectionHeader("Performance")

            VStack(
                spacing: 0
            ) {

                MetricRow(
                    title: "Typical Distance",
                    value: club.averageDistanceText
                )

                Divider()

                MetricRow(
                    title: "Best 5% Distance",
                    value: club.longestDistanceText
                )

            }

            Divider()

            // MARK: Accuracy

            sectionHeader("Accuracy")

            VStack(
                spacing: 0
            ) {

                MetricRow(
                    title: "Average Offline",
                    value: club.averageLateralText
                )

                Divider()

                MetricRow(
                    title: "Shot Dispersion",
                    value: club.dispersionText
                )

                Divider()

                MetricRow(
                    title: "95% Miss Range",
                    value: club.p95LateralText
                )

            }

            Divider()

            // MARK: AI Coach

            sectionHeader("AI Coach")

            Text(
"""
Your \(club.name) averages \(club.averageDistanceText).

Your average miss offline is \(club.averageLateralText), with a normal dispersion of \(club.dispersionText).

The biggest improvement opportunity is reducing your largest misses.
"""
            )
            .font(.body)
            .foregroundColor(
                Design.Color.secondaryText
            )
            .fixedSize(
                horizontal: false,
                vertical: true
            )

        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 16)
    }

    // MARK: Section Header

    @ViewBuilder
    private func sectionHeader(
        _ title: String
    ) -> some View {

        Text(title)
            .font(.headline)
            .foregroundColor(.primary)

    }

}
