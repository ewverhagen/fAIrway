import Foundation

struct PerformanceData {

    // MARK: - Scoring

    let averageScore: Double
    let averageVsPar: Double

    let par3Average: Double
    let par4Average: Double
    let par5Average: Double

    // MARK: - Season

    let gir: Double
    let greenReached: Double
    let driverDistance: Double
    let puttsPerHole: Double

    // MARK: - Last Round

    let lastRoundGir: Double
    let lastRoundGreenReached: Double
    let lastRoundDriverDistance: Double
    let lastRoundPutts: Double

    // MARK: - Current Form

    let recentScore: Double
    let recentGir: Double
    let recentPuttsPerHole: Double

    // MARK: - Trends

    let scoreTrend: Double
    let girTrend: Double
    let greenReachedTrend: Double
    let driverTrend: Double
    let puttsPerHoleTrend: Double

}
