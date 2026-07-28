import SwiftUI
import MapKit

// MARK: - Hole Map
//
// Shows the actual hole as a satellite/hybrid map underlay (real MapKit
// imagery, not a synthesized layout), with the player's shots for this hole
// plotted on top using their real recorded GPS coordinates. Wrapped as an
// `NSViewRepresentable` around `MKMapView` (this target is macOS) rather
// than SwiftUI's declarative `Map`, so we get camera heading control,
// `.hybrid` imagery, and on-screen zoom controls.

struct HoleMapView: NSViewRepresentable {

    let hole: Int
    let shots: [ShotDetail]

    func makeNSView(context: Context) -> MKMapView {

        let mapView = MKMapView()

        mapView.delegate = context.coordinator
        mapView.mapType = .hybrid
        mapView.pointOfInterestFilter = .excludingAll

        mapView.showsCompass = true
        // MKScaleView (the scale bar) has a layout feedback loop on macOS
        // when hosted inside a SwiftUI view tree: it invalidates its own
        // intrinsic content size on every redraw, which asks the window to
        // update constraints again, which redraws the scale bar again — a
        // loop that eventually exceeds AppKit's internal "Update
        // Constraints" pass budget and crashes with an NSInternalInconsistency
        // exception. Disabling the scale bar removes the loop entirely; we
        // don't need it for this use case anyway.
        mapView.showsScale = false
        mapView.showsZoomControls = true

        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        mapView.isRotateEnabled = true
        mapView.isPitchEnabled = false

        return mapView

    }

    func updateNSView(_ mapView: MKMapView, context: Context) {

        mapView.removeOverlays(mapView.overlays)
        mapView.removeAnnotations(mapView.annotations)

        guard !shots.isEmpty else { return }

        // Shots for this hole are pulled from every round ever played on
        // this course, then concatenated. If we drew one continuous line
        // through all of them, it would zigzag between unrelated rounds
        // (round A's last shot connected to round B's first shot). Instead,
        // group by round and draw one polyline per round — each is tee,
        // then that round's shots in order.

        let rounds = Self.groupedByRound(shots)

        var allPoints: [CLLocationCoordinate2D] = []

        for round in rounds {

            guard let first = round.shots.first else { continue }

            var path: [CLLocationCoordinate2D] = [
                CLLocationCoordinate2D(
                    latitude: first.latStart,
                    longitude: first.lonStart
                )
            ]

            path.append(
                contentsOf: round.shots.map {
                    CLLocationCoordinate2D(
                        latitude: $0.latEnd,
                        longitude: $0.lonEnd
                    )
                }
            )

            mapView.addOverlay(
                MKPolyline(coordinates: path, count: path.count)
            )

            allPoints.append(contentsOf: path)

        }

        // One tee marker (the tee box is the same real-world spot every
        // round; showing one per round would just stack pins on top of
        // each other), taken from the first round in the list.

        if let teeShot = rounds.first?.shots.first {

            mapView.addAnnotation(
                TeeAnnotation(
                    coordinate: CLLocationCoordinate2D(
                        latitude: teeShot.latStart,
                        longitude: teeShot.lonStart
                    )
                )
            )

        }

        for shot in shots {

            mapView.addAnnotation(
                ShotAnnotation(
                    shot: shot,
                    coordinate: CLLocationCoordinate2D(
                        latitude: shot.latEnd,
                        longitude: shot.lonEnd
                    )
                )
            )

        }

        // Only move the camera when the hole actually changes, so the
        // player's own zoom/pan on the map isn't reset by unrelated
        // SwiftUI re-renders (e.g. scrolling the page).

        guard context.coordinator.lastHole != hole else { return }

        context.coordinator.lastHole = hole

        let heading: CLLocationDirection = {

            guard let firstRoundShots = rounds.first?.shots,
                  let first = firstRoundShots.first,
                  let last = firstRoundShots.last
            else { return 0 }

            return Self.bearingDegrees(
                from: CLLocationCoordinate2D(latitude: first.latStart, longitude: first.lonStart),
                to: CLLocationCoordinate2D(latitude: last.latEnd, longitude: last.lonEnd)
            )

        }()

        mapView.setCamera(
            Self.camera(fitting: allPoints, heading: heading),
            animated: false
        )

    }

    /// Groups shots by round, preserving the order rounds and shots first
    /// appear in — needed so each round's shot path can be drawn as its own
    /// unbroken line.
    private static func groupedByRound(
        _ shots: [ShotDetail]
    ) -> [(roundID: String, shots: [ShotDetail])] {

        var order: [String] = []
        var groups: [String: [ShotDetail]] = [:]

        for shot in shots {

            if groups[shot.roundID] == nil {
                order.append(shot.roundID)
            }

            groups[shot.roundID, default: []].append(shot)

        }

        return order.map { ($0, groups[$0] ?? []) }

    }

    func makeCoordinator() -> Coordinator {

        Coordinator()

    }

    // MARK: Camera

    /// Frames every round's shot path (as a bounding circle around their
    /// centroid) and points the camera so the hole plays up the screen —
    /// south to north, in on-screen terms — regardless of its true compass
    /// bearing.
    private static func camera(
        fitting points: [CLLocationCoordinate2D],
        heading: CLLocationDirection
    ) -> MKMapCamera {

        guard !points.isEmpty else {

            return MKMapCamera(
                lookingAtCenter: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                fromDistance: 200,
                pitch: 0,
                heading: heading
            )

        }

        let centerLat = points.map(\.latitude).reduce(0, +) / Double(points.count)
        let centerLon = points.map(\.longitude).reduce(0, +) / Double(points.count)
        let center = CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon)
        let centerLocation = CLLocation(latitude: centerLat, longitude: centerLon)

        let maxRadius = points
            .map {
                CLLocation(latitude: $0.latitude, longitude: $0.longitude)
                    .distance(from: centerLocation)
            }
            .max() ?? 80

        // Comfortable padding around the full bounding circle, with a
        // sensible floor for very short holes / single putts.
        let distance = max(80, maxRadius * 3.2)

        return MKMapCamera(
            lookingAtCenter: center,
            fromDistance: distance,
            pitch: 0,
            heading: heading
        )

    }

    /// Compass bearing (degrees, clockwise from north) from `start` to `end`.
    private static func bearingDegrees(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) -> CLLocationDirection {

        guard start.latitude != end.latitude ||
              start.longitude != end.longitude
        else { return 0 }

        let lat1 = start.latitude * .pi / 180
        let lat2 = end.latitude * .pi / 180
        let deltaLon = (end.longitude - start.longitude) * .pi / 180

        let y = sin(deltaLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)

        let bearing = atan2(y, x) * 180 / .pi

        return bearing < 0 ? bearing + 360 : bearing

    }

    // MARK: Coordinator

    final class Coordinator: NSObject, MKMapViewDelegate {

        /// Tracks which hole the camera is currently framed on, so we only
        /// recenter on a genuine hole change.
        var lastHole: Int?

        func mapView(
            _ mapView: MKMapView,
            rendererFor overlay: MKOverlay
        ) -> MKOverlayRenderer {

            guard let polyline = overlay as? MKPolyline else {

                return MKOverlayRenderer(overlay: overlay)

            }

            let renderer = MKPolylineRenderer(polyline: polyline)

            renderer.strokeColor = NSColor(Design.Color.focus)
                .withAlphaComponent(0.75)
            renderer.lineWidth = 2

            return renderer

        }

        func mapView(
            _ mapView: MKMapView,
            viewFor annotation: MKAnnotation
        ) -> MKAnnotationView? {

            if let tee = annotation as? TeeAnnotation {

                let identifier = "tee"

                let view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: identifier
                ) as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(
                        annotation: tee,
                        reuseIdentifier: identifier
                    )

                view.annotation = tee
                view.markerTintColor = NSColor(Design.Color.focus)
                view.glyphText = "T"
                view.canShowCallout = true

                return view

            }

            if let shotAnnotation = annotation as? ShotAnnotation {

                let identifier = "shot"

                let view = mapView.dequeueReusableAnnotationView(
                    withIdentifier: identifier
                ) as? MKMarkerAnnotationView
                    ?? MKMarkerAnnotationView(
                        annotation: shotAnnotation,
                        reuseIdentifier: identifier
                    )

                view.annotation = shotAnnotation
                view.markerTintColor = NSColor(
                    shotAnnotation.shot.good ? Design.Color.positive : Design.Color.negative
                )
                view.canShowCallout = true

                return view

            }

            return nil

        }

    }

}

// MARK: - Annotations

private final class TeeAnnotation: NSObject, MKAnnotation {

    let coordinate: CLLocationCoordinate2D
    let title: String? = "Tee"

    init(coordinate: CLLocationCoordinate2D) {

        self.coordinate = coordinate

    }

}

private final class ShotAnnotation: NSObject, MKAnnotation {

    let shot: ShotDetail
    let coordinate: CLLocationCoordinate2D

    var title: String? { shot.club }
    var subtitle: String? { "\(shot.distance) m" }

    init(shot: ShotDetail, coordinate: CLLocationCoordinate2D) {

        self.shot = shot
        self.coordinate = coordinate

    }

}

