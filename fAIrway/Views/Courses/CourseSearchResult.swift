import Foundation

/// One result from searching Golf4Watch's own course directory by name
/// or city. Deliberately doesn't carry a rating/slope — Golf4Watch
/// doesn't have that data at all, which is the whole reason
/// `CourseRating` exists as a separate, locally-entered thing. This is
/// just for finding the exact course name Golf4Watch uses, so it can be
/// typed in correctly rather than guessed at.
struct CourseSearchResult: Identifiable, Codable {

    var id: String {
        "\(name)-\(city)-\(country)"
    }

    let name: String
    let holeCount: Int
    let city: String
    let country: String

    enum CodingKeys: String, CodingKey {

        case name
        case holeCount = "hole_count"
        case city
        case country

    }

}

// MARK: - Display Helpers

extension CourseSearchResult {

    var locationText: String {

        "\(city), \(country) · \(holeCount) holes"

    }

}
