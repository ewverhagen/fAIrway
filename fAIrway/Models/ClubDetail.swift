import Foundation

struct ClubDetail {

    let name: String

    let shotsRecorded: Int

    let averageDistance: Double
    let longestDistance: Double
    let shortestDistance: Double

    let averageForward: Double
    let averageLateral: Double

    let standardDeviationForward: Double
    let standardDeviationLateral: Double
    
    let p50Forward: Double
    let p50Lateral: Double

    let p95Forward: Double
    let p95Lateral: Double
}

// MARK: - Display Helpers

extension ClubDetail {

    var averageDistanceText: String {
        String(
            format: "%.0f m",
            averageDistance
        )
    }

    var longestDistanceText: String {
        String(
            format: "%.0f m",
            longestDistance
        )
    }

    var shortestDistanceText: String {
        String(
            format: "%.0f m",
            shortestDistance
        )
    }

    var averageLateralText: String {
        String(
            format: "%.1f m",
            averageLateral
        )
    }

    var dispersionText: String {
        String(
            format: "%.1f m",
            standardDeviationLateral
        )
    }

    var p50ForwardText: String {
        String(
            format: "%.0f m",
            p50Forward
        )
    }

    var p50LateralText: String {
        String(
            format: "%.1f m",
            p50Lateral
        )
    }

    var p95LateralText: String {
        String(
            format: "%.1f m",
            p95Lateral
        )
    }

    var shotsRecordedText: String {
        "\(shotsRecorded)"
    }

}
