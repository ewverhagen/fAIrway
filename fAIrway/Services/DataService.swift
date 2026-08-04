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

    /// Combines what used to be two separate calls — both need the same
    /// underlying PerformanceAnalyzer result on the Python side, so this
    /// fetches both in a single bridge.py subprocess call instead of two.
    func getPerformanceBundle() -> (
        performance: PerformanceData,
        performanceIndex: PerformanceIndex
    )

    /// The receipts behind the current handicap — the recent
    /// differentials, which ones actually count, and how the index
    /// moved over time. Backs the fourth card on Performance.
    func getHandicapBreakdown() -> HandicapBreakdown

    // MARK: - Insights

    func getInsights() -> InsightsData


    // MARK: - Course Ratings

    func getCourseRatings() -> [CourseRating]

    func saveCourseRating(
        course: String,
        courseRating: Double,
        slopeRating: Int,
        ratingBasisHoles: Int,
        note: String?
    ) throws

    func deleteCourseRating(
        course: String
    ) throws

    /// Searches Golf4Watch's own course directory (their `/courses`
    /// search-by-name-or-city page) — not this app's `course_ratings`
    /// table. Used so a course name can be picked exactly as Golf4Watch
    /// spells it, rather than typed in and hoped-for. Needs a
    /// Golf4Watch login to work, same credentials as sync.
    func searchCourses(
        query: String,
        email: String,
        password: String
    ) throws -> [CourseSearchResult]


    // MARK: - Sync

    func sync(
        email: String,
        password: String
    ) throws

}

