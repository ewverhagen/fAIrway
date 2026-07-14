import Foundation
import Combine


@MainActor
final class AppModel: ObservableObject {


    // MARK: - Services

    private let dataService: DataService



    // MARK: - Published State

    @Published private(set) var dashboard: Dashboard

    @Published private(set) var rounds: [RoundSummary]

    @Published private(set) var clubs: [ClubSummary]

    @Published private(set) var performance: PerformanceData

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

            averageScore: 0,

            averageVsPar: 0,

            par3Average: 0,

            par4Average: 0,

            par5Average: 0,

            gir: 0,

            greenReached: 0,

            driverDistance: 0,

            puttsPerHole: 0,

            lastRoundGir: 0,

            lastRoundGreenReached: 0,

            lastRoundDriverDistance: 0,

            lastRoundPutts: 0,

            recentScore: 0,

            recentGir: 0,

            recentPuttsPerHole: 0,

            scoreTrend: 0,

            girTrend: 0,

            greenReachedTrend: 0,

            driverTrend: 0,

            puttsPerHoleTrend: 0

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
                await self.loadInsights()
            }

        }

        isLoading = false

    }
    
    // MARK: - Club Detail

    func clubDetail(
        for name: String
    ) -> ClubDetail {

        dataService.getClubDetail(
            name: name
        )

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
    private func loadInsights() async {

        let value = await Task.detached {

            self.dataService.getInsights()

        }.value


        insights = value

    }


    // MARK: - Sync

    func sync() {

        guard !isSyncing else {

            return

        }


        isSyncing = true


        Task {

            await Task.detached {

                self.dataService.sync()

            }.value


            await refresh()


            isSyncing = false


            syncMessage =
                "Golf4Watch sync completed successfully."

        }

    }


}
