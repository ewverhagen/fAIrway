import SwiftUI

struct ComparisonHeader: View {

    var body: some View {

        HStack {

            Text("")
                .frame(
                    width: 110,
                    alignment: .leading
                )

            Spacer()

            Text("Lifetime")
                .font(.caption)
                .foregroundColor(
                    Design.Color.secondaryText
                )
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text("Last 10")
                .font(.caption)
                .foregroundColor(
                    Design.Color.secondaryText
                )
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text("Last 5")
                .font(.caption)
                .foregroundColor(
                    Design.Color.secondaryText
                )
                .frame(
                    width: 90,
                    alignment: .trailing
                )

            Text("Last Round")
                .font(.caption)
                .foregroundColor(
                    Design.Color.secondaryText
                )
                .frame(
                    width: 90,
                    alignment: .trailing
                )

        }

    }

}

struct ComparisonHeader_Previews: PreviewProvider {

    static var previews: some View {

        ComparisonHeader()
            .padding()

    }

}
