import Foundation

struct HandicapDifferentialEntry: Identifiable, Codable {

    var id: String {
        date
    }

    let date: String
    let differential: Double
    let counted: Bool

}

struct HandicapHistoryPoint: Identifiable, Codable {

    var id: String {
        date
    }

    let date: String
    let index: Double?

}

struct HandicapBreakdown: Codable {

    let currentIndex: Double?
    let roundsUsed: Int
    let isPlausible: Bool
    let entries: [HandicapDifferentialEntry]
    let history: [HandicapHistoryPoint]

    enum CodingKeys: String, CodingKey {

        case currentIndex = "current_index"
        case roundsUsed = "rounds_used"
        case isPlausible = "is_plausible"
        case entries
        case history

    }

}

// MARK: - Display Helpers

/// Python's `datetime.isoformat()` on a naive (timezone-less) datetime
/// produces e.g. "2025-09-28T12:21:21" — no "Z", no offset. Swift's
/// `ISO8601DateFormatter` expects a timezone designator by default and
/// silently fails to parse a string without one. The rest of this app
/// already works around this in `PythonDataService.getRounds()` with a
/// plain `DateFormatter` and an explicit format string — same fix here,
/// rather than a second, different (and differently broken) approach.
private func parseFairwayDate(_ string: String) -> Date? {

    let formatter = DateFormatter()

    formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"

    formatter.locale = Locale(
        identifier: "en_US_POSIX"
    )

    formatter.timeZone = TimeZone(
        secondsFromGMT: 0
    )

    return formatter.date(from: string)

}

extension HandicapBreakdown {

    var currentIndexText: String {

        currentIndex.map { String(format: "%.1f", $0) } ?? "—"

    }

    /// However many of `entries` are actually flagged `counted` — reads
    /// this off the entries themselves rather than assuming "best 8",
    /// since the real count varies with how much history there is (see
    /// handicap.py's rounds table).
    var countedCount: Int {

        entries.filter(\.counted).count

    }

    /// Parsed dates for the history points, paired with their index —
    /// nil entries (not enough history yet at that point) are dropped
    /// since a chart can't plot them anyway.
    var chartPoints: [(date: Date, index: Double)] {

        history.compactMap { point in

            guard
                let index = point.index,
                let date = parseFairwayDate(point.date)
            else {

                return nil

            }

            return (date: date, index: index)

        }

    }

}

extension HandicapDifferentialEntry {

    var differentialText: String {

        let sign = differential >= 0 ? "+" : ""

        return "\(sign)\(String(format: "%.1f", differential))"

    }

    var dateText: String {

        guard let parsed = parseFairwayDate(date) else {
            return date
        }

        let display = DateFormatter()
        display.dateFormat = "d MMM"

        return display.string(from: parsed)

    }

}

