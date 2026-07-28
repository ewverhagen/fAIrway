import Foundation
import CoreGraphics

/// Mirrors `geometry.latlon_to_xy` from the Python analytics engine
/// (Python/src/fairway_ai/geometry.py) so shot coordinates can be converted
/// to local, plottable positions without pulling in MapKit.
enum Geometry {

    static let earthRadius = 6_371_000.0 // metres

    /// Converts a GPS coordinate to local X/Y metres relative to (lat0, lon0).
    ///
    /// x = East (+)
    /// y = North (+)
    ///
    /// Uses the equirectangular approximation — accurate to within a few
    /// centimetres over golf-shot distances, same as the Python side.
    static func latLonToXY(
        lat0: Double, lon0: Double,
        lat1: Double, lon1: Double
    ) -> (x: Double, y: Double) {

        let lat0Rad = lat0 * .pi / 180
        let lat1Rad = lat1 * .pi / 180
        let lon0Rad = lon0 * .pi / 180
        let lon1Rad = lon1 * .pi / 180

        let x = (lon1Rad - lon0Rad) * cos((lat0Rad + lat1Rad) / 2) * earthRadius
        let y = (lat1Rad - lat0Rad) * earthRadius

        return (x, y)
    }
}

/// One shot's start/end position, in local metres (East/North), relative to
/// a shared origin — ready to plot on a Canvas.
struct HoleShotPoint: Identifiable {
    let id: Int
    let club: String
    let good: Bool
    /// Local metres, x = East, y = North.
    let start: CGPoint
    let end: CGPoint
}

extension Array where Element == ShotDetail {

    /// Converts this hole's shots into local (metres, East/North) start/end
    /// points, relative to the first shot's start position — so every shot
    /// in the array ends up on one shared, plottable coordinate plane.
    ///
    /// Note: this treats all shots in the array as sharing one origin, which
    /// is correct within a single round's path down a hole. If shots from
    /// *different* rounds are mixed together (as `AppModel.shots(course:
    /// hole:)` currently does), they'll still plot relative to the very
    /// first shot's tee position, so different rounds may not line up
    /// perfectly with each other — good enough to see shot shape, but not a
    /// substitute for the Python side's round-aware, bearing-normalized
    /// dispersion analysis used elsewhere (see DispersionView).
    func localizedPoints() -> [HoleShotPoint] {
        guard let origin = first else { return [] }

        return map { shot in
            let start = Geometry.latLonToXY(
                lat0: origin.latStart, lon0: origin.lonStart,
                lat1: shot.latStart, lon1: shot.lonStart
            )
            let end = Geometry.latLonToXY(
                lat0: origin.latStart, lon0: origin.lonStart,
                lat1: shot.latEnd, lon1: shot.lonEnd
            )
            return HoleShotPoint(
                id: shot.id,
                club: shot.club,
                good: shot.good,
                start: CGPoint(x: start.x, y: start.y),
                end: CGPoint(x: end.x, y: end.y)
            )
        }
    }
}
