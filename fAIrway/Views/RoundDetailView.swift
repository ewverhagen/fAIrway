import SwiftUI


struct RoundDetailView: View {
    
    struct FairwaySelector: View {

        @Binding var selection: FairwayHit

        var body: some View {

            HStack(spacing: 10) {

                arrow(
                    systemName: "arrow.up.left",
                    value: .left
                )

                arrow(
                    systemName: "arrow.up",
                    value: .center
                )

                arrow(
                    systemName: "arrow.up.right",
                    value: .right
                )

            }

        }

        @ViewBuilder
        private func arrow(
            systemName: String,
            value: FairwayHit
        ) -> some View {

            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(
                    selection == value
                    ? .green
                    : .secondary
                )
                .contentShape(Rectangle())
                .onTapGesture {

                    selection =
                        selection == value
                        ? .none
                        : value

                }

        }

    }

    let round: RoundSummary


    @EnvironmentObject
    private var appModel: AppModel


    @State private var detail: RoundDetail?



    var body: some View {
        
        
        ScrollView {
            
            
            VStack(
                alignment: .leading,
                spacing: Design.Spacing.large
            ) {
                
                
                // MARK: Header
                
                VStack(
                    alignment: .leading,
                    spacing: Design.Spacing.small
                ) {
                    
                    
                    Text(round.course)
                        .font(
                            Design.Font.pageTitle
                        )
                        .bold()
                    
                    
                    Text(round.dateText)
                        .font(
                            Design.Font.caption
                        )
                        .foregroundColor(
                            Design.Color.secondaryText
                        )
                    
                }
                
                
                
                // MARK: - Summary
                
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20),
                        GridItem(.flexible(), spacing: 20)
                    ],
                    spacing: 24
                ) {
                    
                    
                    // MARK: Score Summary
                    
                    InfoCard(
                        title: "Score"
                    ) {
                        
                        
                        VStack(
                            spacing: 0
                        ) {
                            
                            
                            Text(
                                detail?.scoreText ?? "-"
                            )
                            .font(
                                .system(
                                    size: 40,
                                    weight: .bold
                                )
                            )
                            .padding(
                                .bottom,
                                8
                            )
                            
                            
                            
                            MetricRow(
                                title: "Par",
                                value:
                                    detail?.parText ?? "-"
                            )
                            
                            
                            Divider()
                            
                            
                            MetricRow(
                                title: "Putts",
                                value:
                                    detail?.puttsText ?? "-"
                            )


                            Divider()


                            MetricRow(
                                title: "Stableford",
                                value:
                                    detail?.stablefordText ?? "-"
                            )


                            if detail?.stableford != nil {

                                Text(
                                    "* estimated — strokes spread evenly across holes, not by official stroke index"
                                )
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.trailing)
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .trailing
                                )
                                .padding(.top, 4)

                            }
                            
                        }
                        
                    }
                    
                    // MARK: Approach
                    
                    InfoCard(
                        title: "Approach"
                    ) {
                        
                        VStack(
                            spacing: 0
                        ) {
                            
                            
                            MetricRow(
                                title: "GIR",
                                value:
                                    detail?.girText ?? "-"
                            )
                            
                            
                            Divider()
                            
                            
                            MetricRow(
                                title: "Green reached",
                                value:
                                    detail?.greenReachedText ?? "-"
                            )
                            
                        }
                        
                    }
                    
                    // MARK: Front / Back 9
                    
                    InfoCard(
                        title: "Nine Breakdown"
                    ) {
                        
                        VStack(
                            spacing: 12
                        ) {
                            
                            HStack {
                                
                                Spacer()
                                
                                Text("Front 9")
                                    .frame(
                                        width: 70
                                    )
                                
                                Text("Back 9")
                                    .frame(
                                        width: 70
                                    )
                                
                            }
                            .font(.caption)
                            .foregroundColor(
                                Design.Color.secondaryText
                            )
                            
                            Divider()
                            
                            HStack {
                                
                                Text("Score")
                                
                                Spacer()
                                
                                Text(
                                    detail?.frontNineScoreText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                                Text(
                                    detail?.backNineScoreText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                            }
                            
                            Divider()
                            
                            HStack {
                                
                                Text("Putts")
                                
                                Spacer()
                                
                                Text(
                                    detail?.frontNinePuttsText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                                Text(
                                    detail?.backNinePuttsText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                            }
                            
                            Divider()
                            
                            HStack {
                                
                                Text("Fairways")
                                
                                Spacer()
                                
                                Text(
                                    detail?.frontNineFairwaysText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                                Text(
                                    detail?.backNineFairwaysText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )
                                
                            }

                            Divider()

                            HStack {

                                Text("Stableford")

                                Spacer()

                                Text(
                                    detail?.frontNineStablefordText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )

                                Text(
                                    detail?.backNineStablefordText ?? "-"
                                )
                                .frame(
                                    width: 70
                                )

                            }
                            
                        }
                        
                    }
                    
                }
                
                
                
                // MARK: Scorecard
                
                InfoCard(
                    title: "Scorecard"
                ) {
                    
                    
                    VStack(
                        spacing: 0
                    ) {
                        
                        
                        HStack {
                            
                            Text("Hole")
                                .frame(
                                    maxWidth: .infinity,
                                    alignment: .leading
                                )
                            
                            
                            Text("Par")
                                .frame(
                                    width: 50,
                                    alignment: .center
                                )
                            
                            
                            Text("Score")
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )
                            
                            
                            Text("Putts")
                                .frame(
                                    width: 60,
                                    alignment: .center
                                )

                            Text("Stableford")
                                .frame(
                                    width: 90,
                                    alignment: .center
                                )
                            
                            Text("Fairway Hit")
                                .frame(
                                    width: 90
                                    
                                )
                            
                        }
                        .font(.caption)
                        .foregroundColor(
                            Design.Color.secondaryText
                        )
                        .padding(.vertical, 8)
                        
                        
                        
                        Divider()
                        
                        
                        
                        ForEach(
                            detail?.holes ?? []
                        ) { hole in
                            
                            HStack {
                                
                                Text("\(hole.hole)")
                                    .frame(
                                        maxWidth: .infinity,
                                        alignment: .leading
                                    )
                                
                                Text("\(hole.par)")
                                    .foregroundColor(
                                        Design.Color.secondaryText
                                    )
                                    .frame(
                                        width: 50,
                                        alignment: .center
                                    )
                                
                                Text("\(hole.score)")
                                    .foregroundColor(
                                        
                                        hole.score <= hole.par - 1
                                        ? .blue
                                        
                                        : hole.score == hole.par
                                        ? .green
                                        
                                        : hole.score == hole.par + 1
                                        ? .orange
                                        
                                        : .red
                                        
                                    )
                                    .fontWeight(
                                        
                                        hole.score == hole.par
                                        ? .regular
                                        : .semibold
                                        
                                    )
                                    .frame(
                                        width: 60,
                                        alignment: .center
                                    )
                                
                                Text("\(hole.putts)")
                                    .foregroundColor(
                                        
                                        hole.putts == 1
                                        ? .green
                                        
                                        : hole.putts >= 3
                                        ? .red
                                        : .primary
                                        
                                    )
                                    .fontWeight(
                                        
                                        hole.putts == 2
                                        ? .regular
                                        : .semibold
                                        
                                    )
                                    .frame(
                                        width: 60,
                                        alignment: .center
                                    )

                                Text(
                                    hole.stablefordPointsText
                                )
                                .foregroundColor(
                                    Design.Color.secondaryText
                                )
                                .frame(
                                    width: 90,
                                    alignment: .center
                                )
                                
                                Group {
                                    
                                    if hole.tracksFairway {
                                        
                                        FairwaySelector(
                                            selection: Binding(
                                                get: {
                                                    detail?.holes.first {
                                                        $0.id == hole.id
                                                    }?.fairway ?? .none
                                                },
                                                set: { value in
                                                    
                                                    guard var current = detail else {
                                                        return
                                                    }
                                                    
                                                    guard let index = current.holes.firstIndex(
                                                        where: {
                                                            $0.id == hole.id
                                                        }
                                                    ) else {
                                                        return
                                                    }
                                                    
                                                    current.holes[index].fairway = value

                                                    FairwayStorage.save(
                                                        value,
                                                        roundID: round.id,
                                                        hole: current.holes[index].hole
                                                    )

                                                    detail = current
                                                    
                                                }
                                            )
                                        )
                                        
                                    } else {
                                        
                                        Text("-")
                                            .foregroundColor(
                                                Design.Color.secondaryText
                                            )
                                        
                                    }
                                    
                                }
                                .frame(
                                    width: 90,
                                    alignment: .center
                                )
                                
                            }
                            .padding(.vertical, 6)
                            
                            if hole.id != detail?.holes.last?.id {
                                
                                Divider()
                                
                            }
                            
                        }
                        
                    }
                    
                }
                
            }
            .padding(
                Design.Spacing.xLarge
            )
            
        }
        .task {
            
            var loaded = appModel.roundDetail(
                for: round.id
            )
            
            for index in loaded.holes.indices {
                
                loaded.holes[index].fairway =
                FairwayStorage.load(
                    roundID: round.id,
                    hole: loaded.holes[index].hole
                )
                
            }
            
            detail = loaded
            
        }
    }
}

