import SwiftUI


struct InfoCard<Content: View>: View {


    let title: String

    let content: Content



    init(
        title: String,
        @ViewBuilder content: () -> Content
    ) {

        self.title = title

        self.content = content()

    }



    var body: some View {


        VStack(
            alignment: .leading,
            spacing: Design.Spacing.large
        ) {


            Text(title)
                .font(.headline)
                .fontWeight(.semibold)



            Divider()



            content

        }
        .padding(24)
        .frame(
            maxWidth: .infinity,
            minHeight: 220,
            alignment: .leading
        )
        .background(

            RoundedRectangle(
                cornerRadius: 16
            )
            .fill(
                Design.Color.cardBackground
            )

        )
        .overlay(

            RoundedRectangle(
                cornerRadius: 16
            )
            .stroke(
                Color.primary.opacity(0.06),
                lineWidth: 1
            )

        )
        .shadow(
            color: .black.opacity(0.04),
            radius: 8,
            y: 2
        )

    }

}



struct InfoCard_Previews: PreviewProvider {


    static var previews: some View {


        VStack {


            InfoCard(
                title: "Last Round"
            ) {


                VStack(
                    alignment: .leading
                ) {


                    Text("89")
                        .font(
                            .largeTitle.bold()
                        )


                    Text("Amelisweerd")

                }

            }


        }
        .padding()

    }

}
