import SwiftUI

struct ExecutiveSummaryWidget: View {

    @EnvironmentObject
    private var appModel: AppModel

    var body: some View {

        VStack(
            alignment: .leading,
            spacing: Design.Spacing.medium
        ) {

                Text("Executive Summary")
                    .font(.title3.bold())

                Divider()

                Text(appModel.insight.headline)
                    .font(.headline)

                Text(appModel.insight.summary)
                    .font(.body)
                    .foregroundColor(Design.Color.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()

        }
        .padding()
        .frame(maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(nsColor: .controlBackgroundColor))
        )

    }

}
