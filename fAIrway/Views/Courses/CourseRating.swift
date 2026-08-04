import Foundation

struct CourseRating: Identifiable, Codable {

    var id: String {
        course
    }

    let course: String
    let courseRating: Double
    let slopeRating: Int
    let ratingBasisHoles: Int
    let note: String?

    enum CodingKeys: String, CodingKey {

        case course
        case courseRating = "course_rating"
        case slopeRating = "slope_rating"
        case ratingBasisHoles = "rating_basis_holes"
        case note

    }

}

// MARK: - Display Helpers

extension CourseRating {

    var courseRatingText: String {
        String(format: "%.1f", courseRating)
    }

    var slopeRatingText: String {
        "\(slopeRating)"
    }

    var ratingBasisHolesText: String {
        "\(ratingBasisHoles) holes"
    }

}
