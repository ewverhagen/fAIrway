import Foundation


struct RoundDetail: Codable {

    let score: Int
    let par: Int
    let putts: Int

    let stableford: Int

    let course: String
    let date: Date

    var holes: [HoleDetail]

    var shots: [ShotDetail]

}



// MARK: - Hole Detail

enum FairwayHit: String, Codable {

    case none
    case left
    case center
    case right

}

struct HoleDetail: Identifiable, Codable {

    let id = UUID()

    let hole: Int
    let par: Int
    let score: Int
    let putts: Int

    var fairway: FairwayHit = .none

    // `id` is deliberately left out here — it's just a fresh identifier
    // for SwiftUI's `ForEach`, not data that needs to survive a round trip
    // through `RoundDetailDiskCache`. Without this, Swift's synthesized
    // Codable still works (a `let` with a default value is silently
    // skipped on decode either way), but warns about it; naming the keys
    // explicitly says the same thing on purpose instead of by accident.
    enum CodingKeys: String, CodingKey {

        case hole
        case par
        case score
        case putts
        case fairway

    }

    var tracksFairway: Bool {

        par == 4 || par == 5

    }

}



// MARK: - Shot Detail

struct ShotDetail: Identifiable, Codable {

    let id: Int

    /// The round this shot belongs to. Needed because `AppModel.shots(course:
    /// hole:)` aggregates shots for a hole across every round played on a
    /// course — without this, there'd be no way to tell where one round's
    /// shots end and the next begins.
    let roundID: String

    let hole: Int
    let club: String
    let distance: Int
    let good: Bool

    // Raw GPS as recorded by Golf4Watch — start/end of this shot.
    let latStart: Double
    let lonStart: Double
    let latEnd: Double
    let lonEnd: Double

}



// MARK: - Display Helpers

extension RoundDetail {


    var scoreText: String {

        "\(score)"

    }


    var parText: String {

        "\(par)"

    }


    var stablefordText: String {

        "\(stableford)"

    }


    var puttsText: String {

        "\(putts)"

    }


    var holesPlayedText: String {

        "\(holes.count)"

    }

    // MARK: Approach Metrics

    var girCount: Int {

        holes.filter { hole in

            let shotsBeforePutting =
                hole.score - hole.putts

            return shotsBeforePutting <= hole.par - 2

        }
        .count

    }



    var greenReachedCount: Int {

        holes.filter { hole in

            let shotsBeforePutting =
                hole.score - hole.putts

            return shotsBeforePutting <= hole.par - 1

        }
        .count

    }



    var girText: String {

        "\(girCount) / \(holes.count)"

    }



    var greenReachedText: String {

        "\(greenReachedCount) / \(holes.count)"

    }

    // MARK: Nine Summaries


    var frontNineHoles: [HoleDetail] {

        Array(
            holes.prefix(9)
        )

    }



    var backNineHoles: [HoleDetail] {

        Array(
            holes.dropFirst(9)
        )

    }



    var frontNineScore: Int {

        frontNineHoles.reduce(0) { total, hole in

            total + hole.score

        }

    }



    var backNineScore: Int {

        backNineHoles.reduce(0) { total, hole in

            total + hole.score

        }

    }



    var frontNinePutts: Int {

        frontNineHoles.reduce(0) { total, hole in

            total + hole.putts

        }

    }



    var backNinePutts: Int {

        backNineHoles.reduce(0) { total, hole in

            total + hole.putts

        }

    }



    var frontNineScoreText: String {

        "\(frontNineScore)"

    }



    var backNineScoreText: String {

        "\(backNineScore)"

    }



    var frontNinePuttsText: String {

        "\(frontNinePutts)"

    }



    var backNinePuttsText: String {

        "\(backNinePutts)"

    }



    var dateText: String {

        let formatter = DateFormatter()

        formatter.dateStyle = .long

        return formatter.string(
            from: date
        )

    }
    // MARK: - Fairways

    var frontNineFairwaysText: String {

        let holes = frontNineHoles.filter {

            $0.tracksFairway

        }

        let hits = holes.filter {

            $0.fairway != .none

        }.count

        return "\(hits)/\(holes.count)"

    }

    var backNineFairwaysText: String {

        let holes = backNineHoles.filter {

            $0.tracksFairway

        }

        let hits = holes.filter {

            $0.fairway != .none

        }.count

        return "\(hits)/\(holes.count)"

    }

}



// MARK: - Hole Helpers

extension HoleDetail {


    var scoreText: String {

        "\(score)"

    }


    var puttsText: String {

        "\(putts)"

    }

}




