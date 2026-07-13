import Foundation

struct Dashboard {

    let handicap: Double
    let lastRoundScore: Int
    let lastCourse: String
    let roundsPlayed: Int
    let driverDistance: Int
    let lastUpdated: Date

}

// MARK: - Display Helpers

extension Dashboard {

    var handicapText: String {
        String(format: "%.1f", handicap)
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
