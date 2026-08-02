import Foundation

struct Dashboard {

    /// nil when there isn't enough round history yet to estimate one —
    /// see `HandicapAnalyzer` on the Python side. A real, computed,
    /// unofficial estimate otherwise (not the hardcoded placeholder
    /// this used to be).
    let handicap: Double?
    let lastRoundScore: Int
    let lastCourse: String
    let roundsPlayed: Int
    let driverDistance: Int
    let lastUpdated: Date

}

// MARK: - Display Helpers

extension Dashboard {

    var handicapText: String {

        guard let handicap else {
            return "—"
        }

        return String(format: "%.1f", handicap)

    }

    var lastRoundScoreText: String {
        "\(lastRoundScore)"
    }

    var roundsPlayedText: String {
        "\(roundsPlayed)"
    }

    var driverDistanceText: String {
        "\(driverDistance) m"
    }

    var lastUpdatedText: String {

        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full

        return "Updated \(formatter.localizedString(for: lastUpdated, relativeTo: Date()))"

    }

}

