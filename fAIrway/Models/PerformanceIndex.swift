import Foundation

// ---------------------------------------------------------
// Performance Index
// ---------------------------------------------------------

struct PerformanceIndex: Codable {

    let lastRound: PerformanceIndexRow

    let recent: PerformanceIndexRow

    let overall: PerformanceIndexRow

    enum CodingKeys: String, CodingKey {

        case lastRound = "last_round"

        case recent

        case overall

    }

}

// ---------------------------------------------------------
// Performance Index Row
// ---------------------------------------------------------

struct PerformanceIndexRow: Codable {

    let teeGame: Double

    let approach: Double

    let putting: Double

    enum CodingKeys: String, CodingKey {

        case teeGame = "tee_game"

        case approach

        case putting

    }

}
