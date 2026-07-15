import Foundation

struct RoundSummary: Identifiable {

    let id: String

    let score: Int

    let course: String

    let date: Date

    let drivingDistance: Int

    let puttsPerHole: [Int]

    let holesPlayed: Int

}


// MARK: - Display Helpers

extension RoundSummary {

    var scoreText: String {

        "\(score)"

    }

    var drivingDistanceText: String {

        "\(drivingDistance) m"

    }

    var dateText: String {

        let formatter = DateFormatter()

        formatter.dateStyle = .long

        return formatter.string(
            from: date
        )

    }

    var isNineHole: Bool {

        holesPlayed == 9

    }

    var isEighteenHole: Bool {

        holesPlayed == 18

    }

}
