import Foundation

final class PythonDataService: DataService {
    
    private let engine = PythonEngine.shared
    
    // MARK: - Dashboard
    
    func getDashboard() -> Dashboard {
        
        do {
            
            let data = try engine.execute(
                command: "dashboard"
            )
            
            let response = try JSONDecoder().decode(
                DashboardResponse.self,
                from: data
            )
            
            return Dashboard(
                
                handicap: response.handicap,
                
                lastRoundScore: response.lastRoundScore,
                
                lastCourse: response.lastCourse,
                
                roundsPlayed: response.roundsPlayed,
                
                driverDistance: Int(
                    response.driverAverage
                ),
                
                lastUpdated: Date()
                
            )
            
        } catch {
            
            print("DASHBOARD ERROR")
            print(error)
            
            return Dashboard(
                
                handicap: nil,
                
                lastRoundScore: 0,
                
                lastCourse: "",
                
                roundsPlayed: 0,
                
                driverDistance: 0,
                
                lastUpdated: Date()
                
            )
            
        }
        
    }
    // MARK: - Executive Insight

    func getInsight() -> InsightReport {

        do {

            let data = try engine.execute(
                command: "insight"
            )

            return try JSONDecoder().decode(
                InsightReport.self,
                from: data
            )

        } catch {

            print(error)

            return InsightReport(
                headline: "Insight unavailable",
                summary: "No executive summary available."
            )

        }

    }
    // MARK: - Insights
    
    func getInsights() -> InsightsData {
        
        do {
            
            let data = try engine.execute(
                command: "insights"
            )
            
            return try JSONDecoder().decode(
                InsightsData.self,
                from: data
            )
            
        } catch {
            
            print("INSIGHTS ERROR")
            print(error)
            
            return .empty
            
        }
        
    }
    
    // MARK: - Rounds

    func getRounds() -> [RoundSummary] {

        do {

            let data = try engine.execute(
                command: "rounds"
            )

            let response = try JSONDecoder().decode(
                RoundsResponse.self,
                from: data
            )

            let formatter = DateFormatter()

            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            formatter.locale = Locale(
                identifier: "en_US_POSIX"
            )
            formatter.timeZone = TimeZone(
                secondsFromGMT: 0
            )

            return response.items

                .map { item in

                    RoundSummary(

                        id: item.id,

                        score: item.score,

                        course: item.course,

                        date: formatter.date(
                            from: item.date
                        ) ?? .distantPast,

                        drivingDistance: Int(
                            item.drivingDistance
                        ),

                        puttsPerHole:
                            item.puttsPerHole ?? [],

                        holesPlayed:
                            item.holesPlayed

                    )

                }

                .sorted {

                    $0.date > $1.date

                }

        } catch {

            print("ROUNDS ERROR")
            print(error)

            return []

        }

    }
    
    // MARK: - Clubs
    
    func getClubs() -> [ClubSummary] {
        
        do {
            
            let data = try engine.execute(
                command: "clubs"
            )
            
            let response = try JSONDecoder().decode(
                ClubsResponse.self,
                from: data
            )
            
            return response.items.map {
                
                ClubSummary(
                    
                    id: $0.id,
                    
                    name: $0.name,
                    
                    averageDistance: Int(
                        $0.averageDistance
                    ),
                    
                    longestShot: Int(
                        $0.longestDistance
                    ),
                    
                    shortestShot: Int(
                        $0.shortestDistance
                    ),
                    
                    averageOffline:
                        $0.averageOffline,
                    
                    shotsRecorded:
                        $0.shotsRecorded
                    
                )
                
            }
            
        } catch {
            
            print("CLUBS ERROR")
            print(error)
            
            return []
            
        }
        
    }
    
    
    // MARK: - Club Detail
    
    func getClubDetail(
        name: String
    ) -> ClubDetail {
        
        do {
            
            let data = try engine.execute(
                command: "club \(name)"
            )
            
            let response = try JSONDecoder().decode(
                ClubDetailResponse.self,
                from: data
            )
            
            return ClubDetail(

                name: response.name,

                shotsRecorded:
                    response.shotsRecorded,

                averageDistance:
                    response.averageDistance,

                longestDistance:
                    response.longestDistance,

                shortestDistance:
                    response.shortestDistance,

                averageForward:
                    response.averageForward,

                averageLateral:
                    response.averageLateral,

                standardDeviationForward:
                    response.stdForward,

                standardDeviationLateral:
                    response.stdLateral,

                p50Forward:
                    response.p50Forward,

                p50Lateral:
                    response.p50Lateral,

                p95Forward:
                    response.p95Forward,

                p95Lateral:
                    response.p95Lateral,

                correlationForwardLateral:
                    response.correlationForwardLateral

            )
            
        } catch {
            
            print("CLUB DETAIL ERROR")
            print(error)
            
            return ClubDetail(
                
                name: name,
                
                shotsRecorded: 0,
                
                averageDistance: 0,
                
                longestDistance: 0,
                
                shortestDistance: 0,
                
                averageForward: 0,
                
                averageLateral: 0,
                
                standardDeviationForward: 0,
                
                standardDeviationLateral: 0,
                
                p50Forward: 0,
                
                p50Lateral: 0,
                
                p95Forward: 0,
                
                p95Lateral: 0,

                correlationForwardLateral: 0
                
            )
            
        }
        
    }
    
    
    // MARK: - Round Detail
    
    func getRoundDetail(
        id: String
    ) -> RoundDetail {
        
        do {
            
            let data = try engine.execute(
                command: "round-detail \(id)"
            )
            
            let response = try JSONDecoder().decode(
                RoundDetailResponse.self,
                from: data
            )
            
            return RoundDetail(
                
                score:
                    response.summary.score,
                
                par:
                    response.summary.par,
                
                putts:
                    response.summary.putts,
                
                stableford: response.summary.stableford,
                
                course: "",
                
                date: Date(),
                
                holes: response.holes.map {
                    
                    HoleDetail(

                        hole: $0.hole,

                        par: $0.par,

                        score: $0.score,

                        putts: $0.putts,

                        stablefordPoints: $0.stableford,

                        fairway: .none

                
                        
                    )
                    
                },
                
                shots: response.shots.map {
                    
                    ShotDetail(
                        
                        id:
                            $0.id,

                        roundID:
                            id,
                        
                        hole:
                            Int(
                                $0.holeNum
                            ) ?? 0,
                        
                        club:
                            $0.club,
                        
                        distance:
                            Int(
                                $0.distance
                            ) ?? 0,
                        
                        good:
                            $0.good == "1",

                        latStart:
                            $0.latStart,

                        lonStart:
                            $0.lonStart,

                        latEnd:
                            $0.latEnd,

                        lonEnd:
                            $0.lonEnd
                        
                    )
                    
                }
                
            )
            
        } catch {
            
            print("ROUND DETAIL ERROR")
            print(error)
            
            return RoundDetail(
                
                score: 0,
                
                par: 0,
                
                putts: 0,
                
                stableford: nil,
                
                course: "",
                
                date: Date(),
                
                holes: [],
                
                shots: []
                
            )
            
        }
        
    }
    
    // MARK: - Performance

    func getPerformanceBundle() -> (
        performance: PerformanceData,
        performanceIndex: PerformanceIndex
    ) {

        do {

            let data = try engine.execute(
                command: "performance-bundle"
            )

            let response = try JSONDecoder().decode(
                PerformanceBundleResponse.self,
                from: data
            )

            let performance = PerformanceData(

                // MARK: - Scoring

                averageScore:
                    response.performance.averageScore,

                averageVsPar:
                    response.performance.averageVsPar,

                par3Average:
                    response.performance.par3Average,

                par4Average:
                    response.performance.par4Average,

                par5Average:
                    response.performance.par5Average,

                // MARK: - Lifetime

                gir:
                    response.performance.gir,

                greenReached:
                    response.performance.greenReached,

                driverDistance:
                    response.performance.driverDistance,

                puttsPerHole:
                    response.performance.puttsPerHole,

                // MARK: - Last Round

                lastRoundGir:
                    response.performance.lastRoundGir,

                lastRoundGreenReached:
                    response.performance.lastRoundGreenReached,

                lastRoundDriverDistance:
                    response.performance.lastRoundDriverDistance,

                lastRoundPutts:
                    response.performance.lastRoundPutts,

                // MARK: - Last 5

                recentScore:
                    response.performance.recentScore,

                recentGir:
                    response.performance.recentGir,

                recentGreenReached:
                    response.performance.recentGreenReached,

                recentDriverDistance:
                    response.performance.recentDriverDistance,

                recentPuttsPerHole:
                    response.performance.recentPuttsPerHole,

                // MARK: - Last 10

                tenRoundScore:
                    response.performance.tenRoundScore,

                tenRoundGir:
                    response.performance.tenRoundGir,

                tenRoundGreenReached:
                    response.performance.tenRoundGreenReached,

                tenRoundDriverDistance:
                    response.performance.tenRoundDriverDistance,

                tenRoundPuttsPerHole:
                    response.performance.tenRoundPuttsPerHole,

                // MARK: - Trends

                scoreTrend:
                    response.performance.scoreTrend,

                girTrend:
                    response.performance.girTrend,

                greenReachedTrend:
                    response.performance.greenReachedTrend,

                driverTrend:
                    response.performance.driverTrend,

                puttsPerHoleTrend:
                    response.performance.puttsPerHoleTrend

            )

            return (
                performance: performance,
                performanceIndex: response.performanceIndex
            )

        } catch {

            print("PERFORMANCE ERROR")
            print(error)

            let performance = PerformanceData(

                // MARK: - Scoring

                averageScore: 0,
                averageVsPar: 0,

                par3Average: 0,
                par4Average: 0,
                par5Average: 0,

                // MARK: - Lifetime

                gir: 0,
                greenReached: 0,
                driverDistance: 0,
                puttsPerHole: 0,

                // MARK: - Last Round

                lastRoundGir: 0,
                lastRoundGreenReached: 0,
                lastRoundDriverDistance: 0,
                lastRoundPutts: 0,

                // MARK: - Last 5

                recentScore: 0,
                recentGir: 0,
                recentGreenReached: 0,
                recentDriverDistance: 0,
                recentPuttsPerHole: 0,

                // MARK: - Last 10

                tenRoundScore: 0,
                tenRoundGir: 0,
                tenRoundGreenReached: 0,
                tenRoundDriverDistance: 0,
                tenRoundPuttsPerHole: 0,

                // MARK: - Trends

                scoreTrend: 0,
                girTrend: 0,
                greenReachedTrend: 0,
                driverTrend: 0,
                puttsPerHoleTrend: 0

            )

            let performanceIndex = PerformanceIndex(

                lastRound: PerformanceIndexRow(
                    teeGame: 0,
                    approach: 0,
                    putting: 0
                ),

                recent: PerformanceIndexRow(
                    teeGame: 0,
                    approach: 0,
                    putting: 0
                ),

                overall: PerformanceIndexRow(
                    teeGame: 0,
                    approach: 0,
                    putting: 0
                )

            )

            return (
                performance: performance,
                performanceIndex: performanceIndex
            )

        }

    }

    func getHandicapBreakdown() -> HandicapBreakdown {

        do {

            let data = try engine.execute(
                command: "handicap-breakdown"
            )

            return try JSONDecoder().decode(
                HandicapBreakdown.self,
                from: data
            )

        } catch {

            print("HANDICAP BREAKDOWN ERROR")
            print(error)

            return HandicapBreakdown(
                currentIndex: nil,
                roundsUsed: 0,
                isPlausible: true,
                entries: [],
                history: []
            )

        }

    }

    // MARK: - Sync

    func sync(
        email: String,
        password: String
    ) throws {

        let data = try engine.execute(

            command:
                #"sync "\#(email)" "\#(password)""#

        )

        // Still useful in the Xcode console during development, but no
        // longer the only place a failure is visible — see AppModel.sync,
        // which now actually surfaces the thrown error to the user.
        print(

            String(

                data: data,

                encoding: .utf8

            ) ?? ""

        )

    }

    // MARK: - Course Ratings

    func getCourseRatings() -> [CourseRating] {

        do {

            let data = try engine.execute(
                command: "course-ratings"
            )

            let response = try JSONDecoder().decode(
                CourseRatingsResponse.self,
                from: data
            )

            return response.items

        } catch {

            print("COURSE RATINGS ERROR")
            print(error)

            return []

        }

    }

    func saveCourseRating(
        course: String,
        courseRating: Double,
        slopeRating: Int,
        ratingBasisHoles: Int,
        note: String?
    ) throws {

        let noteArgument = note.map { #" "\#($0)""# } ?? ""

        try engine.execute(

            command:
                #"save-course-rating "\#(course)" \#(courseRating) \#(slopeRating) \#(ratingBasisHoles)\#(noteArgument)"#

        )

    }

    func deleteCourseRating(
        course: String
    ) throws {

        try engine.execute(

            command:
                #"delete-course-rating "\#(course)""#

        )

    }

    func searchCourses(
        query: String,
        email: String,
        password: String
    ) throws -> [CourseSearchResult] {

        let data = try engine.execute(

            command:
                #"search-courses "\#(query)" "\#(email)" "\#(password)""#

        )

        let response = try JSONDecoder().decode(
            CourseSearchResponse.self,
            from: data
        )

        return response.items

    }

    // MARK: - JSON Models

    private struct CourseSearchResponse: Codable {

        let items: [CourseSearchResult]

    }

    private struct CourseRatingsResponse: Codable {

        let items: [CourseRating]

    }
    
    private struct DashboardResponse: Codable {
        
        let handicap: Double?
        let roundsPlayed: Int
        let totalShots: Int
        let averageScore: Double
        let bestScore: Int
        let worstScore: Int
        let lastRoundScore: Int
        let lastCourse: String
        let driverAverage: Double
        let aiInsight: String
        
        enum CodingKeys: String, CodingKey {
            
            case handicap
            
            case roundsPlayed = "rounds_played"
            case totalShots = "total_shots"
            
            case averageScore = "average_score"
            
            case bestScore = "best_score"
            case worstScore = "worst_score"
            
            case lastRoundScore = "last_round_score"
            case lastCourse = "last_course"
            
            case driverAverage = "driver_average"
            
            case aiInsight = "ai_insight"
        }
        
    }
    
    
    // MARK: - Rounds
    
    private struct RoundsResponse: Codable {
        
        let items: [PythonRound]
        
    }
    
    
    private struct PythonRound: Codable {
        
        let id: String
        let course: String
        let date: String
        let score: Int
        
        let drivingDistance: Double
        let puttsPerHole: [Int]?
        let holesPlayed: Int
        
        enum CodingKeys: String, CodingKey {
            
            case id
            case course
            case date
            case score
            
            case drivingDistance = "driving_distance"
            case puttsPerHole = "putts_per_hole"
            case holesPlayed = "holes_played"
            
        }
        
    }
    
    
    // MARK: - Clubs
    
    private struct ClubsResponse: Codable {
        
        let items: [PythonClub]
        
    }
    
    
    private struct PythonClub: Codable {
        
        let id: String
        let name: String
        
        let averageDistance: Double
        let longestDistance: Double
        let shortestDistance: Double
        
        let averageOffline: Double
        
        let shotsRecorded: Int
        
        enum CodingKeys: String, CodingKey {
            
            case id
            case name
            
            case averageDistance = "average_distance"
            case longestDistance = "longest_distance"
            case shortestDistance = "shortest_distance"
            
            case averageOffline = "average_offline"
            
            case shotsRecorded = "shots_recorded"
            
        }
        
    }
    
    
    // MARK: - Club Detail
    
    private struct ClubDetailResponse: Codable {

        let name: String

        let shotsRecorded: Int

        let averageDistance: Double
        let longestDistance: Double
        let shortestDistance: Double

        let averageForward: Double
        let averageLateral: Double

        let stdForward: Double
        let stdLateral: Double

        let p50Forward: Double
        let p50Lateral: Double

        let p95Forward: Double
        let p95Lateral: Double

        let correlationForwardLateral: Double
        
        enum CodingKeys: String, CodingKey {

            case name

            case shotsRecorded = "shots_recorded"

            case averageDistance = "average_distance"
            case longestDistance = "longest_distance"
            case shortestDistance = "shortest_distance"

            case averageForward = "average_forward"
            case averageLateral = "average_lateral"

            case stdForward = "std_forward"
            case stdLateral = "std_lateral"

            case p50Forward = "p50_forward"
            case p50Lateral = "p50_lateral"

            case p95Forward = "p95_forward"
            case p95Lateral = "p95_lateral"

            case correlationForwardLateral = "correlation_forward_lateral"
        }
        
    }
    
    
    // MARK: - Round Detail
    
    private struct RoundDetailResponse: Codable {
        
        let summary: RoundSummaryResponse
        let holes: [PythonHole]
        let shots: [PythonShot]
        
    }
    
    
    private struct RoundSummaryResponse: Codable {
        
        let score: Int
        let par: Int
        let putts: Int

        let stableford: Int?
        let stablefordIsEstimate: Bool?

        enum CodingKeys: String, CodingKey {

            case score
            case par
            case putts
            case stableford
            case stablefordIsEstimate = "stableford_is_estimate"

        }
        
    }
    
    
    private struct PythonHole: Codable {
        
        let hole: Int
        let par: Int
        let score: Int
        let putts: Int

        let stableford: Int?
        
    }
    
    
    private struct PythonShot: Codable {
        
        let id: Int
        let club: String
        let distance: String
        let holeNum: String
        let good: String

        // GPS coordinates for this shot's start/end, as recorded by
        // Golf4Watch. Decoded leniently (numeric or numeric-as-string, same
        // defensive approach as the other fields above) since the round-detail
        // command passes these through from the raw parsed HTML mostly as-is.
        let latStart: Double
        let lonStart: Double
        let latEnd: Double
        let lonEnd: Double
        
        enum CodingKeys: String, CodingKey {
            
            case id
            case club
            case distance
            case holeNum
            case good
            case latStart = "lat_start"
            case lonStart = "lon_start"
            case latEnd = "lat_end"
            case lonEnd = "lon_end"
            
        }
        
        init(
            from decoder: Decoder
        ) throws {
            
            let container = try decoder.container(
                keyedBy: CodingKeys.self
            )
            
            id = try container.decode(
                Int.self,
                forKey: .id
            )
            
            club = try container.decode(
                String.self,
                forKey: .club
            )
            
            distance = try container.decode(
                String.self,
                forKey: .distance
            )
            
            holeNum =
            (
                try? container.decode(
                    String.self,
                    forKey: .holeNum
                )
            ) ?? ""
            
            good =
            (
                try? container.decode(
                    String.self,
                    forKey: .good
                )
            ) ?? "0"

            latStart = Self.decodeFlexibleDouble(container, .latStart)
            lonStart = Self.decodeFlexibleDouble(container, .lonStart)
            latEnd = Self.decodeFlexibleDouble(container, .latEnd)
            lonEnd = Self.decodeFlexibleDouble(container, .lonEnd)
            
        }

        private static func decodeFlexibleDouble(
            _ container: KeyedDecodingContainer<CodingKeys>,
            _ key: CodingKeys
        ) -> Double {

            if let value = try? container.decode(Double.self, forKey: key) {
                return value
            }

            if let text = try? container.decode(String.self, forKey: key),
               let value = Double(text) {
                return value
            }

            return 0
        }
        
    }
    // MARK: - Performance

    private struct PerformanceBundleResponse: Codable {

        let performance: PerformanceResponse
        let performanceIndex: PerformanceIndex

        enum CodingKeys: String, CodingKey {

            case performance
            case performanceIndex = "performance_index"

        }

    }

    private struct PerformanceResponse: Codable {

        // MARK: - Scoring

        let averageScore: Double
        let averageVsPar: Double

        let par3Average: Double
        let par4Average: Double
        let par5Average: Double

        // MARK: - Lifetime

        let gir: Double
        let greenReached: Double
        let driverDistance: Double
        let puttsPerHole: Double

        // MARK: - Last Round

        let lastRoundGir: Double
        let lastRoundGreenReached: Double
        let lastRoundDriverDistance: Double
        let lastRoundPutts: Double

        // MARK: - Last 5

        let recentScore: Double
        let recentGir: Double
        let recentGreenReached: Double
        let recentDriverDistance: Double
        let recentPuttsPerHole: Double

        // MARK: - Last 10

        let tenRoundScore: Double
        let tenRoundGir: Double
        let tenRoundGreenReached: Double
        let tenRoundDriverDistance: Double
        let tenRoundPuttsPerHole: Double

        // MARK: - Trends

        let scoreTrend: Double
        let girTrend: Double
        let greenReachedTrend: Double
        let driverTrend: Double
        let puttsPerHoleTrend: Double

        enum CodingKeys: String, CodingKey {

            // MARK: - Scoring

            case averageScore = "average_score"
            case averageVsPar = "average_vs_par"

            case par3Average = "par3_average"
            case par4Average = "par4_average"
            case par5Average = "par5_average"

            // MARK: - Lifetime

            case gir
            case greenReached = "green_reached"
            case driverDistance = "driver_distance"
            case puttsPerHole = "putts_per_hole"

            // MARK: - Last Round

            case lastRoundGir = "last_round_gir"
            case lastRoundGreenReached = "last_round_green_reached"
            case lastRoundDriverDistance = "last_round_driver_distance"
            case lastRoundPutts = "last_round_putts"

            // MARK: - Last 5

            case recentScore = "recent_score"
            case recentGir = "recent_gir"
            case recentGreenReached = "recent_green_reached"
            case recentDriverDistance = "recent_driver_distance"
            case recentPuttsPerHole = "recent_putts_per_hole"

            // MARK: - Last 10

            case tenRoundScore = "ten_round_score"
            case tenRoundGir = "ten_round_gir"
            case tenRoundGreenReached = "ten_round_green_reached"
            case tenRoundDriverDistance = "ten_round_driver_distance"
            case tenRoundPuttsPerHole = "ten_round_putts_per_hole"

            // MARK: - Trends

            case scoreTrend = "score_trend"
            case girTrend = "gir_trend"
            case greenReachedTrend = "green_reached_trend"
            case driverTrend = "driver_trend"
            case puttsPerHoleTrend = "putts_per_hole_trend"

        }

    }
    
}



