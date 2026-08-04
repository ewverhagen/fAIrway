import SwiftUI
import Charts

struct Performance: View {

    @EnvironmentObject
    private var appModel: AppModel

    private var performance: PerformanceData {
        appModel.performance
    }

    private var handicapBreakdown: HandicapBreakdown {
        appModel.handicapBreakdown
    }

    var body: some View {

        if !appModel.hasSyncedData {

            NoDataView()

        } else {

        ScrollView {

            VStack(
                alignment: .center,
                spacing: Design.Spacing.large
            ) {

                // MARK: - Title

                HStack {

                    Text("Performance")
                        .font(.largeTitle.bold())

                    Spacer()

                }

                // MARK: - Scoring

                InfoCard(
                    title: "Scoring"
                ) {

                    VStack(spacing: 0) {

                        MetricRow(
                            title: "Average Score",
                            value: String(
                                format: "%.1f",
                                performance.averageScore
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Average vs Par",
                            value: String(
                                format: "+%.1f",
                                performance.averageVsPar
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 3 Average",
                            value: String(
                                format: "%.2f",
                                performance.par3Average
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 4 Average",
                            value: String(
                                format: "%.2f",
                                performance.par4Average
                            )
                        )

                        Divider()

                        MetricRow(
                            title: "Par 5 Average",
                            value: String(
                                format: "%.2f",
                                performance.par5Average
                            )
                        )

                    }

                }
                .frame(maxWidth: 800)

                // MARK: - Bottom Row

                HStack(
                    alignment: .top,
                    spacing: Design.Spacing.large
                ) {
                    
                    // MARK: - Performance Comparison
                    
                    InfoCard(
                        title: "Recent Rounds"
                    ) {
                        
                        VStack(spacing: 0) {
                            
                            ComparisonHeader()
                            
                            Divider()
                            
                            ComparisonRow(
                                
                                title: "Driver Distance",
                                
                                lifetime: String(
                                    format: "%.1f m",
                                    performance.driverDistance
                                ),
                                
                                last10: String(
                                    format: "%.1f m",
                                    performance.tenRoundDriverDistance
                                ),
                                
                                last5: String(
                                    format: "%.1f m",
                                    performance.recentDriverDistance
                                ),
                                
                                lastRound: String(
                                    format: "%.1f m",
                                    performance.lastRoundDriverDistance
                                )
                                
                            )
                            
                            Divider()
                            
                            ComparisonRow(
                                
                                title: "GIR",
                                
                                lifetime: String(
                                    format: "%.1f%%",
                                    performance.gir
                                ),
                                
                                last10: String(
                                    format: "%.1f%%",
                                    performance.tenRoundGir
                                ),
                                
                                last5: String(
                                    format: "%.1f%%",
                                    performance.recentGir
                                ),
                                
                                lastRound: String(
                                    format: "%.1f%%",
                                    performance.lastRoundGir
                                )
                                
                            )
                            
                            Divider()
                            
                            ComparisonRow(
                                
                                title: "Greens",
                                
                                lifetime: String(
                                    format: "%.1f%%",
                                    performance.greenReached
                                ),
                                
                                last10: String(
                                    format: "%.1f%%",
                                    performance.tenRoundGreenReached
                                ),
                                
                                last5: String(
                                    format: "%.1f%%",
                                    performance.recentGreenReached
                                ),
                                
                                lastRound: String(
                                    format: "%.1f%%",
                                    performance.lastRoundGreenReached
                                )
                                
                            )
                            
                            Divider()
                            
                            ComparisonRow(
                                
                                title: "Putts / Hole",
                                
                                lifetime: String(
                                    format: "%.2f",
                                    performance.puttsPerHole
                                ),
                                
                                last10: String(
                                    format: "%.2f",
                                    performance.tenRoundPuttsPerHole
                                ),
                                
                                last5: String(
                                    format: "%.2f",
                                    performance.recentPuttsPerHole
                                ),
                                
                                lastRound: String(
                                    format: "%.2f",
                                    performance.lastRoundPutts
                                )
                                
                            )
                            
                        }
                        
                    }
                    .frame(maxWidth: .infinity)
                    // MARK: - Trends

                    InfoCard(
                        title: "Trends"
                    ) {

                        VStack(spacing: 0) {

                            trendRow(
                                title: "Average Score",
                                value: performance.scoreTrend,
                                suffix: "",
                                positiveIsHigher: false,
                                decimals: 1
                            )

                            Divider()

                            trendRow(
                                title: "Driver Distance",
                                value: performance.driverTrend,
                                suffix: " m",
                                positiveIsHigher: true,
                                decimals: 1
                            )

                            Divider()

                            trendRow(
                                title: "GIR",
                                value: performance.girTrend,
                                suffix: "%",
                                positiveIsHigher: true,
                                decimals: 1
                            )

                            Divider()

                            trendRow(
                                title: "Greens",
                                value: performance.greenReachedTrend,
                                suffix: "%",
                                positiveIsHigher: true,
                                decimals: 1
                            )

                            Divider()

                            trendRow(
                                title: "Putts / Hole",
                                value: performance.puttsPerHoleTrend,
                                suffix: "",
                                positiveIsHigher: false,
                                decimals: 2
                            )

                        }

                    }
                    .frame(maxWidth: .infinity)

                }

                // MARK: - Handicap

                InfoCard(
                    title: "Handicap Index"
                ) {

                    VStack(
                        alignment: .leading,
                        spacing: Design.Spacing.medium
                    ) {

                        Group {

                            HStack(alignment: .firstTextBaseline) {

                                Text(handicapBreakdown.currentIndexText)
                                    .font(.system(size: 40, weight: .bold))
                                    .monospacedDigit()

                                Text(
                                    "from best \(handicapBreakdown.countedCount) of last \(handicapBreakdown.roundsUsed)"
                                )
                                .font(.caption)
                                .foregroundColor(.secondary)

                                Spacer()

                            }

                            if !handicapBreakdown.isPlausible {

                                Label(
                                    "This doesn't look right — a negative index almost always means a course rating or slope is wrong somewhere. Check Settings → Course Ratings.",
                                    systemImage: "exclamationmark.triangle.fill"
                                )
                                .font(.caption)
                                .foregroundColor(.orange)
                                .padding(8)
                                .background(
                                    Color.orange.opacity(0.1)
                                )
                                .cornerRadius(6)

                            }

                        }

                        if !handicapBreakdown.chartPoints.isEmpty {

                            Chart(
                                handicapBreakdown.chartPoints,
                                id: \.date
                            ) { point in

                                LineMark(
                                    x: .value("Date", point.date),
                                    y: .value("Index", point.index)
                                )
                                .foregroundStyle(.blue)

                                PointMark(
                                    x: .value("Date", point.date),
                                    y: .value("Index", point.index)
                                )
                                .foregroundStyle(.blue)

                            }
                            .frame(height: 180)

                        }

                        Divider()

                        differentialsList

                    }

                }
                .frame(maxWidth: 800)

            }
            .frame(maxWidth: 1400)
            .padding(32)

        }
        .background(
            Color(
                nsColor: .windowBackgroundColor
            )
        )

        }

    }

    // MARK: - Differentials List

    @ViewBuilder
    private var differentialsList: some View {

        VStack(
            alignment: .leading,
            spacing: 8
        ) {

            Text("Differentials — highlighted ones are counted toward the index above")
                .font(.caption)
                .foregroundColor(.secondary)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 90), spacing: 8)
                ],
                alignment: .leading,
                spacing: 8
            ) {

                ForEach(handicapBreakdown.entries) { entry in

                    VStack(
                        alignment: .leading,
                        spacing: 2
                    ) {

                        Text(entry.dateText)
                            .font(.caption2)
                            .foregroundColor(.secondary)

                        Text(entry.differentialText)
                            .font(.callout)
                            .fontWeight(entry.counted ? .bold : .regular)
                            .monospacedDigit()

                    }
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        entry.counted
                            ? Color.blue.opacity(0.15)
                            : Color.clear
                    )
                    .cornerRadius(6)

                }

            }

        }

    }

    // MARK: - Trend Row

    @ViewBuilder
    private func trendRow(
        title: String,
        value: Double,
        suffix: String,
        positiveIsHigher: Bool,
        decimals: Int
    ) -> some View {

        let improving = positiveIsHigher ? value >= 0 : value <= 0

        let arrow = improving ? "↑" : "↓"

        let color: Color = improving ? .green : .red

        HStack {

            Text(title)
                .fontWeight(.medium)

            Spacer()

            Text(
                "\(arrow) " +
                String(
                    format: "%.\(decimals)f",
                    abs(value)
                ) +
                suffix
            )
            .foregroundColor(color)
            .fontWeight(.semibold)
            .monospacedDigit()

        }
        .padding(.vertical, 8)

    }

}

struct Performance_Previews: PreviewProvider {

    static var previews: some View {

        Performance()
            .environmentObject(
                AppModel()
            )

    }

}

