import SwiftUI


struct MetricRow: View {


    let title: String

    let value: String

    let valueColor: Color



    init(
        title: String,
        value: String,
        valueColor: Color = .primary
    ) {

        self.title = title

        self.value = value

        self.valueColor = valueColor

    }



    var body: some View {


        HStack {


            Text(title)
                .font(
                    .system(
                        size: 14
                    )
                )
                .foregroundColor(
                    Design.Color.secondaryText
                )


            Spacer()


            Text(value)
                .font(
                    .system(
                        size: 15,
                        weight: .semibold
                    )
                )
                .foregroundColor(
                    valueColor
                )
                .monospacedDigit()

        }
        .padding(
            .vertical,
            2
        )
        .frame(
            minHeight: 28
        )

    }

}
