import Foundation


struct ClubSummary: Identifiable {

    let id: String

    let name: String

    let averageDistance: Int

    let longestShot: Int

    let shortestShot: Int

    let averageOffline: Double

    let shotsRecorded: Int

}



// MARK: - Display Helpers

extension ClubSummary {


    var distanceText: String {

        "\(averageDistance) m"

    }



    var longestShotText: String {

        "\(longestShot) m"

    }



    var shortestShotText: String {

        "\(shortestShot) m"

    }



    var averageOfflineText: String {

        String(
            format: "%.1f m",
            averageOffline
        )

    }



    var shotsRecordedText: String {

        "\(shotsRecorded)"

    }

}
