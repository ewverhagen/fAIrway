import SwiftUI

struct Performance: View {

    @EnvironmentObject
    private var appModel: AppModel

    private var performance: PerformanceData {
        appModel.performance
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

