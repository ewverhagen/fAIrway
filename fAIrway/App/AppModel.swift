import Foundation
import Combine

enum CourseSearchError: LocalizedError {

    case noSavedLogin

    var errorDescription: String? {

        switch self {

        case .noSavedLogin:

            return "Save your Golf4Watch login first — sync with \"remember me\" checked, then try searching again."

        }

    }

}

@MainActor
final class AppModel: ObservableObject {

    /// Fetches (off the main actor) every round not already in
    /// `roundDetailCache` — from the in-memory cache seeded at launch from
    /// disk, or from a prior fetch this session — and persists the result.
    /// Unlike the old version, this never wipes the existing cache first,
    /// since a completed round's detail never changes; only newly-synced
    /// rounds need fetching.
    @MainActor
    func preloadRoundDetails() async {

        for round in rounds where roundDetailCache[round.id] == nil {

            let detail = await Task.detached { [dataService] in

                dataService.getRoundDetail(id: round.id)

            }.value

            roundDetailCache[round.id] = detail

        }

        persistRoundDetailCache()

    }
    
    // MARK: - Services
    
    private let dataService: DataService
    private var clubDetailCache: [String: ClubDetail] = [:]

    /// Round details are expensive to fetch (each is a `bridge.py`
    /// subprocess call) but never change once a round is complete, so they
    /// are cached both in memory for this session and on disk across
    /// launches — see `RoundDetailDiskCache` below.
    private var roundDetailCache: [String: RoundDetail] = [:]
    
    // MARK: - Published State
    
    @Published private(set) var dashboard: Dashboard
    
    @Published private(set) var rounds: [RoundSummary]
    
    @Published private(set) var lastRoundDetail: RoundDetail
    
    @Published private(set) var clubs: [ClubSummary]
    
    @Published private(set) var performance: PerformanceData
    
    @Published private(set) var performanceIndex: PerformanceIndex

    @Published private(set) var handicapBreakdown = HandicapBreakdown(
        currentIndex: nil,
        roundsUsed: 0,
        isPlausible: true,
        entries: [],
        history: []
    )
    
    @Published private(set) var insights: InsightsData
    @Published private(set) var insight = InsightReport(
        headline: "Loading...",
        summary: "Generating executive summary..."
    )
    
    
    // MARK: - Status
    
    @Published var syncMessage: String?
    
    @Published var isSyncing = false
    
    @Published var isLoading = true

    /// Whether there's actually any synced round data to show yet. Several
    /// commands re-parse a round's HTML on every call rather than reading
    /// pre-computed data, so a fresh install (or fresh Debug build) with no
    /// sync yet would otherwise silently show zeroed-out dashboards/charts
    /// instead of a "sync to get started" prompt. Recomputed after every
    /// `refresh()` and `sync()` so it stays accurate.
    @Published private(set) var hasSyncedData = false
    
    // MARK: - Initialization
    
    init(
        dataService: DataService = PythonDataService()
    ) {
        
        self.dataService = dataService

        // Warm the in-memory cache from disk immediately, so any round
        // already fetched in a previous launch is instant this time —
        // no Python subprocess call needed for it at all.
        roundDetailCache = RoundDetailDiskCache.load()

        // Cheap filesystem check, safe to do synchronously here — no
        // Python subprocess involved.
        hasSyncedData = PythonEngine.shared.hasDownloadedRounds

        //
        // Empty models.
        // The window appears immediately.
        //
        
        dashboard = Dashboard(
            
            handicap: 0,
            
            lastRoundScore: 0,
            
            lastCourse: "",
            
            roundsPlayed: 0,
            
            driverDistance: 0,
            
            lastUpdated: Date()
            
        )
        
        rounds = []
        
        lastRoundDetail = RoundDetail(
            score: 0,
            par: 0,
            putts: 0,
            stableford: nil,
            course: "",
            date: Date(),
            holes: [],
            shots: []
        )
        
        clubs = []
        
        performance = PerformanceData(
            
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
        
        performanceIndex = PerformanceIndex(
            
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
               
        insights = .empty
        
        insight = InsightReport(
            headline: "Loading...",
            summary: "Generating executive summary..."
        )
        Task {
            
            await refresh()
            
        }
    }
    
    // MARK: - Refresh
    
    func refresh() async {
        
        isLoading = true

        hasSyncedData = PythonEngine.shared.hasDownloadedRounds
        
        await withTaskGroup(of: Void.self) { group in
            
            group.addTask {
                await self.loadDashboard()
            }
            
            group.addTask {
                await self.loadRounds()
            }
            
            group.addTask {
                await self.loadClubs()
            }
            
            group.addTask {
                await self.loadPerformanceBundle()
            }

            group.addTask {
                await self.loadHandicapBreakdown()
            }
            
            group.addTask {
                await self.loadInsights()
            
            }
            group.addTask {
                await self.loadInsight()
            }
            
        }
        
        isLoading = false

        // Fill in any rounds not already cached (new since last launch, or
        // this is the very first launch) without blocking the UI — once
        // this finishes, every hole/shot-map view for any course is an
        // instant cache hit instead of a Python subprocess call.
        Task.detached(priority: .utility) { [weak self] in

            await self?.preloadRoundDetails()

        }
        
    }
    
    
    // MARK: - Club Detail

    func clubDetail(
        for name: String
    ) -> ClubDetail {

        if let cached = clubDetailCache[name] {
            return cached
        }

        let detail = dataService.getClubDetail(
            name: name
        )

        clubDetailCache[name] = detail

        return detail

    }
    
    // MARK: - Round Detail

    private func loadRoundDetail(
        for id: String
    ) -> RoundDetail {

        dataService.getRoundDetail(
            id: id
        )

    }
    // MARK: - Cached Round Detail

    func roundDetail(
        for id: String
    ) -> RoundDetail {

        if let cached = roundDetailCache[id] {

            return cached

        }

        let detail = loadRoundDetail(
            for: id
        )

        roundDetailCache[id] = detail

        persistRoundDetailCache()

        return detail

    }

    /// Empties both the in-memory cache and the on-disk file, so the next
    /// time any round is opened it's fetched fresh from Python rather than
    /// returning a stale cached value. Exposed for Settings — useful after
    /// a calculation change, or just to force a clean refetch, without
    /// having to go find and delete the cache file by hand (which is what
    /// this replaces).
    func clearRoundDetailCache() {

        roundDetailCache = [:]

        persistRoundDetailCache()

    }

    // MARK: - Course Ratings

    func courseRatings() async -> [CourseRating] {

        await Task.detached {

            self.dataService.getCourseRatings()

        }.value

    }

    func saveCourseRating(
        course: String,
        courseRating: Double,
        slopeRating: Int,
        ratingBasisHoles: Int,
        note: String?
    ) async throws {

        try await Task.detached {

            try self.dataService.saveCourseRating(
                course: course,
                courseRating: courseRating,
                slopeRating: slopeRating,
                ratingBasisHoles: ratingBasisHoles,
                note: note
            )

        }.value

    }

    func deleteCourseRating(
        course: String
    ) async throws {

        try await Task.detached {

            try self.dataService.deleteCourseRating(
                course: course
            )

        }.value

    }

    /// Searches Golf4Watch's own course directory. Uses the Golf4Watch
    /// login saved in Keychain (the same one "remember me" on the sync
    /// screen saves) rather than asking for it again here.
    func searchCourses(
        query: String
    ) async throws -> [CourseSearchResult] {

        guard let credentials = KeychainService.shared.load() else {

            throw CourseSearchError.noSavedLogin

        }

        return try await Task.detached {

            try self.dataService.searchCourses(
                query: query,
                email: credentials.email,
                password: credentials.password
            )

        }.value

    }

    /// Writes the current round detail cache to disk in the background.
    /// Cheap to call often — the write happens off the main actor and the
    /// UI never waits on it.
    private func persistRoundDetailCache() {

        let snapshot = roundDetailCache

        Task.detached(priority: .utility) {

            RoundDetailDiskCache.save(snapshot)

        }

    }
    
    // MARK: Courses
    var courses: [Course] {

        let grouped = Dictionary(
            grouping: rounds,
            by: \.course
        )

        return grouped
            .map { name, rounds in

                Course(
                    name: name,
                    roundsPlayed: rounds.count
                )

            }
            .sorted {
                $0.name < $1.name
            }

    }
    func shots(
        course: String,
        hole: Int
    ) -> [ShotDetail] {

        rounds
            .filter { $0.course == course }
            .flatMap { round in
                roundDetail(for: round.id).shots
            }
            .filter { shot in
                shot.hole == hole
            }

    }

    /// Async, off-main-actor equivalent of `shots(course:hole:)`.
    ///
    /// The synchronous version above calls into `PythonEngine`, which
    /// blocks on a subprocess for every round not yet in
    /// `roundDetailCache`. Calling that directly from a view's `body` (as
    /// opposed to `.task`) reruns it on every SwiftUI re-render and mutates
    /// `roundDetailCache` mid-render, which SwiftUI does not tolerate — it
    /// manifests as "Publishing changes from within view updates" warnings,
    /// AttributeGraph cycles, and, compounded with any view that also does
    /// its own layout (e.g. a MapKit `NSViewRepresentable`), can blow past
    /// AppKit's internal constraint-update budget and crash. Views that need
    /// this data should call this async version from `.task(id:)` instead.
    func shotsAsync(
        course: String,
        hole: Int
    ) async -> [ShotDetail] {

        var results: [ShotDetail] = []

        for round in rounds where round.course == course {

            let detail: RoundDetail

            if let cached = roundDetailCache[round.id] {

                detail = cached

            } else {

                detail = await Task.detached { [dataService] in

                    dataService.getRoundDetail(id: round.id)

                }.value

                roundDetailCache[round.id] = detail

                persistRoundDetailCache()

            }

            results.append(
                contentsOf: detail.shots.filter { $0.hole == hole }
            )

        }

        return results

    }
    
    // MARK: - Performance
    
    func performanceData() -> PerformanceData {
        
        performance
        
    }
    
    func performanceIndexData() -> PerformanceIndex {
        
        performanceIndex
        
    }
    
    // MARK: - Loaders
    
    private func loadDashboard() async {
        
        let value = await Task.detached {
            
            self.dataService.getDashboard()
            
        }.value
        
        dashboard = value
        
    }
    
    private func loadRounds() async {

        let value = await Task.detached {

            self.dataService.getRounds()

        }.value

        rounds = value


        if let latest = value.first {

            let detail: RoundDetail

            if let cached = roundDetailCache[latest.id] {

                detail = cached

            } else {

                detail = await Task.detached { [dataService] in

                    dataService.getRoundDetail(id: latest.id)

                }.value

                roundDetailCache[latest.id] = detail

                persistRoundDetailCache()

            }

            lastRoundDetail = detail

        }

    }
    
    private func loadClubs() async {
        
        let value = await Task.detached {
            
            self.dataService.getClubs()
            
        }.value
        
        clubs = value
        
    }
    
    private func loadPerformanceBundle() async {
        
        let value = await Task.detached {
            
            self.dataService.getPerformanceBundle()
            
        }.value
        
        performance = value.performance
        performanceIndex = value.performanceIndex
        
    }

    private func loadHandicapBreakdown() async {

        let value = await Task.detached {

            self.dataService.getHandicapBreakdown()

        }.value

        handicapBreakdown = value

    }
    
    
    private func loadInsights() async {
        
        let value = await Task.detached {
            
            self.dataService.getInsights()
            
        }.value
        
        insights = value
        
    }
    private func loadInsight() async {

        let value = await Task.detached {

            self.dataService.getInsight()

        }.value

        insight = value

    }
    
    // MARK: - Sync

    @MainActor
    func sync(
        email: String,
        password: String,
        rememberMe: Bool
    ) async {

        guard !isSyncing else {
            return
        }

        // Allow SwiftUI to finish the current update cycle
        await Task.yield()

        isSyncing = true

        defer {

            isSyncing = false

        }


        do {

            try await Task.detached(
                priority: .userInitiated
            ) {

                try self.dataService.sync(
                    email: email,
                    password: password
                )

            }
            .value


            if rememberMe {

                KeychainService.shared.save(
                    email: email,
                    password: password
                )

            } else {

                KeychainService.shared.delete()

            }


            // Allow the sheet/button update to complete
            await Task.yield()

            await refresh()


            // Publish after refresh completes
            await Task.yield()

            syncMessage =
                "Golf4Watch sync completed successfully."

        } catch {

            // A failed sync shouldn't touch stored credentials (saving a
            // wrong password would just make the next attempt worse) or
            // trigger a refresh — just report what actually happened.

            syncMessage =
                "Golf4Watch sync failed: \(error.localizedDescription)"

        }

    }
}


