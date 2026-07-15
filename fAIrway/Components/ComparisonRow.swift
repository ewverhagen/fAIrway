import SwiftUI

struct ComparisonRow: View {

    let title: String

    let lifetime: String

    let last10: String

    let last5: String

    let lastRound: String

    var body: some View {

        HStack(
            alignment: .top
        ) {

            Text(title)
                .font(
                    .system(size: 14)
                )
                .foregroundColor(
                    Design.Color.secondaryText
                )
                .frame(
                    width: 110,
                    alignment: .leading
                )
                .fixedSize(
                    horizontal: false,
                    vertical: true
                )

            Spacer()

            Text(lifetime)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(.primary)
                .monospacedDigit()
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text(last10)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(.primary)
                .monospacedDigit()
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text(last5)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(.primary)
                .monospacedDigit()
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text(lastRound)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(.primary)
                .monospacedDigit()
                .frame(
                    width: 90,
                    alignment: .trailing
                )

        }
        .padding(
            .vertical,
            6
        )

    }

}

struct ComparisonRow_Previews: PreviewProvider {

    static var previews: some View {

        ComparisonRow(

            title: "Driver",

            lifetime: "212.8 m",

            last10: "213.8 m",

            last5: "210.9 m",

            lastRound: "212.1 m"

        )
        .padding()

    }

}
