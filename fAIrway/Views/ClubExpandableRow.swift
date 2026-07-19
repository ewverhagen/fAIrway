import SwiftUI

struct ClubExpandableRow: View {

    let club: ClubSummary
    let isExpanded: Bool
    let action: () -> Void

    var body: some View {

        VStack(spacing: 0) {

            Button(action: action) {

                HStack(spacing: 12) {

                    Image(systemName:
                            isExpanded
                            ? "chevron.down"
                            : "chevron.right")
                        .font(.caption.bold())

                    Text(club.name)
                        .font(.headline)
                        .fontWeight(.semibold)

                    Spacer()

                    Text(club.distanceText)
                        .fontWeight(.semibold)

                }
                .foregroundColor(
                    isExpanded
                    ? .white
                    : .primary
                )
                .padding(.horizontal, Design.Row.horizontalPadding)
                .padding(.vertical, Design.Row.verticalPadding)
                .frame(minHeight: Design.Row.height)
                .background(
                    isExpanded
                    ? Design.Color.selectedBackground
                    : Color.clear
                )

            }
            .buttonStyle(.plain)

            if isExpanded {

                Divider()

                ClubDetailViewLoader(
                    clubName: club.name
                )
                .padding()

            }

        }
        .background(
            Design.Color.cardBackground
        )
        .overlay(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
            .stroke(
                isExpanded
                ? Design.Color.selectedBorder
                : Color.clear,
                lineWidth: 1
            )
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
        )
        .animation(
            .spring(
                response: 0.30,
                dampingFraction: 0.85
            ),
            value: isExpanded
        )

    }

}
