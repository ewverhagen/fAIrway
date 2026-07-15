import SwiftUI

struct SettingsView: View {

    @EnvironmentObject
    private var appModel: AppModel

    private var rows: [(String, String)] {

        [

            ("Profile", appModel.settings.profile),

            ("Recent Rounds", "\(appModel.settings.recentRounds)"),

            ("Driver Filter", "\(appModel.settings.driverFilter) m"),

            ("Minimum Club Samples", "\(appModel.settings.minimumClubSamples)"),

            ("Strokes Gained Bucket", "\(appModel.settings.strokesGainedBucket)"),

            ("Driver Benchmark", appModel.settings.driverDistance),

            ("GIR Benchmark", appModel.settings.gir),

            ("Putting Benchmark", appModel.settings.putts)

        ]

    }

    var body: some View {

        ScrollView {

            VStack(

                alignment: .leading,

                spacing: 32

            ) {

                // MARK: Header

                Text("Settings")
                    .font(
                        .system(
                            size: 40,
                            weight: .bold
                        )
                    )

                Text(
                    "Current Analytics Configuration"
                )
                .font(.title3)
                .foregroundColor(
                    Design.Color.secondaryText
                )

                // MARK: Settings Card

                InfoCard(
                    title: "Python Settings"
                ) {

                    VStack(

                        spacing: 0

                    ) {

                        ForEach(

                            Array(rows.enumerated()),

                            id: \.offset

                        ) { index, row in

                            HStack {

                                Text(row.0)
                                    .fontWeight(.medium)

                                Spacer()

                                Text(row.1)
                                    .foregroundColor(
                                        Design.Color.secondaryText
                                    )

                            }
                            .padding(.vertical, 10)

                            if index < rows.count - 1 {

                                Divider()

                            }

                        }

                    }

                }

                Spacer()

            }
            .padding(40)
            .frame(
                maxWidth: 900,
                alignment: .topLeading
            )

        }
        .background(
            Color(
                nsColor: .windowBackgroundColor
            )
        )

    }

}

struct SettingsView_Previews: PreviewProvider {

    static var previews: some View {

        SettingsView()
            .environmentObject(
                AppModel()
            )

    }

}
