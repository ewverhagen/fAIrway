import SwiftUI


struct ComparisonRow: View {


    let title: String

    let season: String

    let last: String



    var body: some View {


        HStack(
            alignment: .top
        ) {


            Text(title)
                .font(
                    .system(
                        size: 14
                    )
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


            Text(season)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(
                    .primary
                )
                .monospacedDigit()
                .frame(
                    width: 90,
                    alignment: .trailing
                )


            Text(last)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(
                    .primary
                )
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

            title: "Driver Distance",

            season: "213.3 m",

            last: "212.1 m"

        )
        .padding()

    }

}
