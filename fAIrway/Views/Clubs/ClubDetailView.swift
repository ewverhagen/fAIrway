import SwiftUI

struct ClubDetailView: View {

    let club: ClubDetail

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: Design.Layout.sectionSpacing
        ) {

            sectionHeader("Dispersion")

            HStack(
                alignment: .top,
                spacing: Design.Layout.gridSpacing
            ) {

                statisticsCard
                    .frame(maxWidth: 360)

                dispersionCard
                    .frame(maxWidth: .infinity)

            }

            Divider()

            sectionHeader("Club Summary")

            Text(clubSummary)
                .font(Design.Font.body)
                .foregroundColor(Design.Color.secondaryText)
                .fixedSize(horizontal: false, vertical: true)

        }
        .padding(.horizontal, Design.Card.padding)
        .padding(.top, Design.Spacing.small)
        .padding(.bottom, Design.Card.padding)

    }

}

// MARK: - Cards

private extension ClubDetailView {

    var statisticsCard: some View {

        VStack(spacing: 0) {

            MetricRow(
                title: "Typical Distance",
                value: club.averageDistanceText
            )

            Divider()

            MetricRow(
                title: "Best 5% Distance",
                value: club.longestDistanceText
            )

            Divider()

            MetricRow(
                title: "Average Offline",
                value: club.averageLateralText
            )

            Divider()

            MetricRow(
                title: "Normal Spread",
                value: club.dispersionText
            )

            Divider()

            MetricRow(
                title: "95% Spread",
                value: club.p95LateralText
            )

        }
        .padding(Design.Card.padding)
        .frame(maxWidth: .infinity)
        .background(Design.Color.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
        )

    }

    var dispersionCard: some View {

        DispersionView(
            club: club
        )
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .padding(Design.Card.padding)
        .background(Design.Color.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
        )

    }

}

// MARK: - Summary

private extension ClubDetailView {

    var clubSummary: String {

        let lateralDescription: String

        if abs(club.averageLateral) < 0.5 {

            lateralDescription = "on the target line"

        } else {

            let direction = club.averageLateral < 0 ? "left" : "right"

            lateralDescription = "\(abs(club.averageLateral).formatted(.number.precision(.fractionLength(1)))) m \(direction) of the target line"

        }

        return """
        Your \(club.name) averages \(club.averageDistanceText).

        Your typical shot finishes \(lateralDescription). Most shots land within ±\(club.dispersionText) of the targetline, while 95% finish within ±\(club.p95LateralText).
        """

    }

}

// MARK: - Helpers

private extension ClubDetailView {

    @ViewBuilder
    func sectionHeader(
        _ title: String
    ) -> some View {

        Text(title)
            .font(Design.Font.sectionTitle)
            .foregroundColor(.primary)

    }

}
