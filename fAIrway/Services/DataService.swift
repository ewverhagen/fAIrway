import Foundation

protocol DataService {

    // MARK: - Dashboard

    func getDashboard() -> Dashboard
    
    func getInsight() -> InsightReport

    // MARK: - Rounds

    func getRounds() -> [RoundSummary]

    // MARK: - Clubs

    func getClubs() -> [ClubSummary]

    func getClubDetail(
        name: String
    ) -> ClubDetail

    // MARK: - Round Detail

    func getRoundDetail(
        id: String
    ) -> RoundDetail

    // MARK: - Performance

    func getPerformance() -> PerformanceData

    // MARK: - Performance Index

    func getPerformanceIndex() -> PerformanceIndex

    // MARK: - Insights

    func getInsights() -> InsightsData


    // MARK: - Sync

    func sync(
        email: String,
        password: String
    ) throws

}

