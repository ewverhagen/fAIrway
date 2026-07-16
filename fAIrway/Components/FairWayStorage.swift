import Foundation

enum FairwayStorage {

    private static let prefix = "fairway"

    static func load(
        roundID: String,
        hole: Int
    ) -> FairwayHit {

        let key = "\(prefix).\(roundID).\(hole)"

        guard let value = UserDefaults.standard.string(
            forKey: key
        ) else {

            return .none

        }

        return FairwayHit(
            rawValue: value
        ) ?? .none

    }

    static func save(
        _ fairway: FairwayHit,
        roundID: String,
        hole: Int
    ) {

        let key = "\(prefix).\(roundID).\(hole)"

        UserDefaults.standard.set(
            fairway.rawValue,
            forKey: key
        )

    }

}
