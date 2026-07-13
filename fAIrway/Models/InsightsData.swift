import Foundation


struct InsightSection: Codable {


    let status: String

    let assessment: String

    let strength: String

    let opportunity: String

    let practice: [String]



    static let empty = InsightSection(

        status: "",

        assessment: "",

        strength: "",

        opportunity: "",

        practice: []

    )

}


struct InsightsData: Codable {


    let teeGame: InsightSection

    let approach: InsightSection

    let putting: InsightSection



    enum CodingKeys: String, CodingKey {

        case teeGame = "tee_game"

        case approach

        case putting

    }



    static let empty = InsightsData(

        teeGame: .empty,

        approach: .empty,

        putting: .empty

    )

}
