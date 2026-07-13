import SwiftUI


struct ComparisonHeader: View {


    var body: some View {


        HStack {


            Spacer()


            Text("All Time")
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
