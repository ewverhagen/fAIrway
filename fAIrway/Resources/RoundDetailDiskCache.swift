import Foundation

/// Persists the round-detail cache (round id → `RoundDetail`, including all
/// of that round's shots) to a single JSON file on disk, so that once a
/// round has been fetched once, it never needs another `bridge.py`
/// subprocess call again — not even across app launches.
///
/// A completed round's detail never changes, so there's no invalidation
/// logic here: entries just accumulate as new rounds get synced.
enum RoundDetailDiskCache {

    private static var fileURL: URL {

        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? FileManager.default.temporaryDirectory

        let directory = base.appendingPathComponent(
            "fAIrway",
            isDirectory: true
        )

        try? FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true
        )

        return directory.appendingPathComponent("round-detail-cache.json")

    }

    /// Loads whatever has been cached so far. Safe to call even if the file
    /// doesn't exist yet (first launch) or is corrupt — returns an empty
    /// cache rather than throwing, since this is purely a performance
    /// optimization and should never block startup or crash on bad data.
    static func load() -> [String: RoundDetail] {

        guard let data = try? Data(contentsOf: fileURL) else {

            return [:]

        }

        return (try? JSONDecoder().decode(
            [String: RoundDetail].self,
            from: data
        )) ?? [:]

    }

    /// Overwrites the on-disk cache with the given snapshot. Called after
    /// every new round detail is fetched; intended to be invoked off the
    /// main actor since this does file I/O.
    static func save(_ cache: [String: RoundDetail]) {

        guard let data = try? JSONEncoder().encode(cache) else {

            return

        }

        try? data.write(to: fileURL, options: .atomic)

    }

}
