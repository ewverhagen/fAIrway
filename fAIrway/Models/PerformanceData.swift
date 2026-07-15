import Foundation

struct PerformanceData {

    // MARK: - Scoring

    let averageScore: Double
    let averageVsPar: Double

    let par3Average: Double
    let par4Average: Double
    let par5Average: Double

    // MARK: - Lifetime

    let gir: Double
    let greenReached: Double
    let driverDistance: Double
    let puttsPerHole: Double

    // MARK: - Last Round

    let lastRoundGir: Double
    let lastRoundGreenReached: Double
    let lastRoundDriverDistance: Double
    let lastRoundPutts: Double

    // MARK: - Last 5 Rounds

    let recentScore: Double
    let recentGir: Double
    let recentGreenReached: Double
    let recentDriverDistance: Double
    let recentPuttsPerHole: Double

    // MARK: - Last 10 Rounds

    let tenRoundScore: Double
    let tenRoundGir: Double
    let tenRoundGreenReached: Double
    let tenRoundDriverDistance: Double
    let tenRoundPuttsPerHole: Double

    // MARK: - Trends

    let scoreTrend: Double
    let girTrend: Double
    let greenReachedTrend: Double
    let driverTrend: Double
    let puttsPerHoleTrend: Double

}
