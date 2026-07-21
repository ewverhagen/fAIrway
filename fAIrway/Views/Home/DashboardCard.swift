import SwiftUI

struct DashboardCard<Content: View>: View {

    let title: String

    @ViewBuilder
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
            spacing: Design.Card.spacing
        ) {

            Text(title)
                .font(
                    Design.Font.widgetTitle
                )
                .foregroundColor(
                    Design.Color.secondaryText
                )


            content

        }
        .padding(
            Design.Card.padding
        )
        .frame(
            maxWidth: .infinity,
            minHeight: Design.Widget.minHeight,
            alignment: .topLeading
        )
        .background(
            Design.Color.cardBackground
        )
        .clipShape(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
        )
        .overlay(
            RoundedRectangle(
                cornerRadius: Design.Radius.card
            )
            .stroke(
                Design.Color.divider,
                lineWidth: 1
            )
        )
        .shadow(
            color: .black.opacity(0.05),
            radius: 8,
            y: 2
        )

    }

}
