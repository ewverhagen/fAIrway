import Foundation
import Combine

@MainActor
final class AppModel: ObservableObject {
    
    // MARK: - Services
    
    private let dataService: DataService
    private var clubDetailCache: [String: ClubDetail] = [:]
    
    // MARK: - Published State
    
    @Published private(set) var dashboard: Dashboard
    
    @Published private(set) var rounds: [RoundSummary]
    
    @Published private(set) var clubs: [ClubSummary]
    
    @Published private(set) var performance: PerformanceData
    
    @Published private(set) var settings: AppSettings
    
    @Published private(set) var performanceIndex: PerformanceIndex
    
    @Published private(set) var insights: InsightsData
    
    // MARK: - Status
    
    @Published var syncMessage: String?
    
    @Published var isSyncing = false
    
    @Published var isLoading = true
    
    // MARK: - Initialization
    
    init(
        dataService: DataService = PythonDataService()
    ) {
        
        self.dataService = dataService
        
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
        
        settings = AppSettings(
            
            profile: "16-20",
            
            recentRounds: 5,
            
            driverFilter: 190,
            
            minimumClubSamples: 30,
            
            strokesGainedBucket: 20,
            
            driverDistance: "auto",
            
            gir: "auto",
            
            putts: "auto"
            
        )
        
        insights = .empty
        
        Task {
            
            await refresh()
            
        }
        
    }
    
    // MARK: - Refresh
    
    func refresh() async {
        
        isLoading = true
        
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
                await self.loadPerformance()
            }
            
            group.addTask {
                await self.loadPerformanceIndex()
            }
            
            group.addTask {
                await self.loadInsights()
            }
            
            group.addTask {
                
                await self.loadSettings()
                
            }
            
        }
        
        isLoading = false
        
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
    
    func roundDetail(
        for id: String
    ) -> RoundDetail {
        
        dataService.getRoundDetail(
            id: id
        )
        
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
        
    }
    
    private func loadClubs() async {
        
        let value = await Task.detached {
            
            self.dataService.getClubs()
            
        }.value
        
        clubs = value
        
    }
    
    private func loadPerformance() async {
        
        let value = await Task.detached {
            
            self.dataService.getPerformance()
            
        }.value
        
        performance = value
        
    }
    
    private func loadPerformanceIndex() async {
        
        let value = await Task.detached {
            
            self.dataService.getPerformanceIndex()
            
        }.value
        
        performanceIndex = value
        
    }
    
    
    private func loadInsights() async {
        
        let value = await Task.detached {
            
            self.dataService.getInsights()
            
        }.value
        
        insights = value
        
    }
    
    private func loadSettings() async {
        
        let value = await Task.detached {
            
            self.dataService.getSettings()
            
        }.value
        
        settings = value
        
    }
    
    // MARK: - Sync
    
    func sync(
        email: String,
        password: String,
        rememberMe: Bool
    ) {
        
        guard !isSyncing else {
            return
        }
        
        isSyncing = true
        
        Task {
            
            await Task.detached {
                
                self.dataService.sync(
                    email: email,
                    password: password
                )
                
            }.value
            
            if rememberMe {
                
                KeychainService.shared.save(
                    email: email,
                    password: password
                )
                
            } else {
                
                KeychainService.shared.delete()
                
            }
            
            await refresh()
            
            isSyncing = false
            
            syncMessage =
            "Golf4Watch sync completed successfully."
            
        }
        
    }
}
