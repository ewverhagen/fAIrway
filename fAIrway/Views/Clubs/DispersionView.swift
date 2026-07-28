import SwiftUI

struct DispersionView: View {

    let club: ClubDetail

    /// Driver and 5 Wood are the only two clubs where exploration (see
    /// `club.py`) found a forward/lateral correlation both strong and
    /// stable enough to model with a rotated ellipse — everywhere else
    /// keeps the simpler, axis-aligned ellipse this view always used.
    private var usesRotatedEllipse: Bool {

        club.name == "Driver" || club.name == "5 Wood"

    }

    /// The dispersion ellipse's principal axes, derived from the club's
    /// forward/lateral covariance (std devs + Pearson r). `semiMajor` and
    /// `semiMinor` are in "1 standard deviation" units along each
    /// principal axis — the same convention the axis-aligned 50% ellipse
    /// already uses for `standardDeviationForward`/`standardDeviationLateral`
    /// directly, just generalized to allow rotation. `angle` is in
    /// radians, measured from the lateral axis toward the forward axis.
    ///
    /// nil when a rotated ellipse isn't appropriate for this club, or the
    /// covariance is degenerate (a stdev of exactly 0, e.g. too few shots).
    private var principalAxes: PrincipalAxes? {

        guard usesRotatedEllipse else { return nil }

        let varForward = club.standardDeviationForward * club.standardDeviationForward
        let varLateral = club.standardDeviationLateral * club.standardDeviationLateral

        guard varForward > 0, varLateral > 0 else { return nil }

        let covariance =
            club.correlationForwardLateral
            * club.standardDeviationForward
            * club.standardDeviationLateral

        let common = (varLateral + varForward) / 2
        let diff = (varLateral - varForward) / 2
        let spread = (diff * diff + covariance * covariance).squareRoot()

        let majorVariance = max(0, common + spread)
        let minorVariance = max(0, common - spread)

        let angle = 0.5 * atan2(2 * covariance, varLateral - varForward)

        return PrincipalAxes(
            angle: angle,
            semiMajor: majorVariance.squareRoot(),
            semiMinor: minorVariance.squareRoot()
        )

    }

    /// Chi-squared 95% quantile for 2 degrees of freedom — the standard
    /// scale factor for a 95% confidence ellipse of a bivariate normal,
    /// applied to the principal-axis standard deviations above. (The
    /// axis-aligned 95% ellipse for other clubs uses empirical percentiles
    /// instead, since it doesn't assume a particular distribution shape —
    /// but a rotated ellipse is inherently a bivariate-normal model, so
    /// this is the correct scale for it specifically.)
    private var ninetyFifthChiScale: Double {

        (5.991).squareRoot()

    }

    private var maxForward: Double {

        let percentileBased = max(
            100,
            ceil((club.p95Forward + 20) / 25) * 25
        )

        guard let axes = principalAxes else { return percentileBased }

        let bounds = rotatedEllipseBounds(
            axes: axes,
            scale: ninetyFifthChiScale
        )

        let rotatedExtent = club.p50Forward + bounds.forward

        let rotatedBased = max(
            100,
            ceil((rotatedExtent + 20) / 25) * 25
        )

        return max(percentileBased, rotatedBased)

    }

    /// The lateral radius of the 95% ellipse: how far the 95th-percentile
    /// shot lands from the median, left-right. Mirrors how `maxForward`
    /// above (and `draw95PercentEllipse` below) treat the forward axis —
    /// `p95Forward - p50Forward` — since `p95Lateral`/`p50Lateral` are the
    /// same kind of raw percentile values, just signed left/right instead
    /// of always-positive distances.
    private var ninetyFifthLateralRadius: Double {

        abs(club.p95Lateral - club.p50Lateral)

    }

    private var maxLateral: Double {

        let leftEdge = club.p50Lateral - ninetyFifthLateralRadius
        let rightEdge = club.p50Lateral + ninetyFifthLateralRadius

        let extent = max(
            abs(leftEdge),
            abs(rightEdge)
        )

        let percentileBased = max(
            15,
            ceil((extent + 5) / 5) * 5
        )

        guard let axes = principalAxes else { return percentileBased }

        let bounds = rotatedEllipseBounds(
            axes: axes,
            scale: ninetyFifthChiScale
        )

        let rotatedLeftEdge = club.p50Lateral - bounds.lateral
        let rotatedRightEdge = club.p50Lateral + bounds.lateral

        let rotatedExtent = max(
            abs(rotatedLeftEdge),
            abs(rotatedRightEdge)
        )

        let rotatedBased = max(
            15,
            ceil((rotatedExtent + 5) / 5) * 5
        )

        return max(percentileBased, rotatedBased)

    }
    private var lateralStep: Double {

        switch maxLateral {

        case ...20:
            return 5

        case ...40:
            return 10

        default:
            return 20

        }

    }

    var body: some View {

        Canvas { context, size in

            let projection = Projection(
                size: size,
                maxForward: maxForward,
                maxLateral: maxLateral
            )

            drawFlag(in: &context, projection: projection)
            
            drawLateralScale(in: &context, projection: projection)

            drawDistanceScale(in: &context, projection: projection)

            drawTargetLine(in: &context, projection: projection)

            draw95PercentEllipse(in: &context, projection: projection)

            draw50PercentEllipse(in: &context, projection: projection)

            drawLandingPoint(in: &context, projection: projection)

        }

    }

}

// MARK: - World Coordinates

private extension DispersionView {

    /// A dispersion ellipse's principal axes: the direction of greatest
    /// spread (`semiMajor`, at `angle` from the lateral axis) and the
    /// perpendicular direction (`semiMinor`), both in "1 standard
    /// deviation" metres.
    struct PrincipalAxes {

        let angle: Double
        let semiMajor: Double
        let semiMinor: Double

    }

    /// Bounding half-extents (lateral, forward) of a rotated ellipse with
    /// the given principal axes, scaled by `scale` (e.g. 1 for a "1 std
    /// dev" ellipse, or `ninetyFifthChiScale` for a 95% one). Standard
    /// closed-form bounding box of a rotated ellipse — used so the chart's
    /// axis range can be sized to guarantee the ellipse fits.
    func rotatedEllipseBounds(
        axes: PrincipalAxes,
        scale: Double
    ) -> (lateral: Double, forward: Double) {

        let a = axes.semiMajor * scale
        let b = axes.semiMinor * scale

        let lateralExtent = (
            (a * cos(axes.angle)) * (a * cos(axes.angle))
            + (b * sin(axes.angle)) * (b * sin(axes.angle))
        ).squareRoot()

        let forwardExtent = (
            (a * sin(axes.angle)) * (a * sin(axes.angle))
            + (b * cos(axes.angle)) * (b * cos(axes.angle))
        ).squareRoot()

        return (
            lateral: lateralExtent,
            forward: forwardExtent
        )

    }

    /// Traces a rotated ellipse in world coordinates (forward/lateral,
    /// metres, centred on the club's median landing point) and projects
    /// each sampled point to screen space individually — rather than
    /// building a `CGRect` and letting `Path(ellipseIn:)` handle it, since
    /// `Projection` scales the forward and lateral axes by different
    /// amounts (the canvas isn't metrically square). Applying a rotation
    /// before that non-uniform scaling would distort the angle and axis
    /// ratio on screen; sampling in world space and projecting each point
    /// keeps the rotation geometrically correct regardless of canvas shape.
    func rotatedEllipsePath(
        axes: PrincipalAxes,
        scale: Double,
        projection: Projection
    ) -> Path {

        var path = Path()

        let a = axes.semiMajor * scale
        let b = axes.semiMinor * scale

        let steps = 96

        for step in 0...steps {

            let t = (Double(step) / Double(steps)) * 2 * Double.pi

            let localLateral = a * cos(t)
            let localForward = b * sin(t)

            let lateralOffset =
                localLateral * cos(axes.angle)
                - localForward * sin(axes.angle)

            let forwardOffset =
                localLateral * sin(axes.angle)
                + localForward * cos(axes.angle)

            let point = projection.point(
                forward: club.p50Forward + forwardOffset,
                lateral: club.p50Lateral + lateralOffset
            )

            if step == 0 {

                path.move(to: point)

            } else {

                path.addLine(to: point)

            }

        }

        path.closeSubpath()

        return path

    }

    struct Projection {

        let size: CGSize

        let maxForward: Double
        let maxLateral: Double

        let margin: CGFloat = 16

        var top: CGFloat { margin }
        var left: CGFloat { margin }

        var bottom: CGFloat {
            size.height - margin
        }

        var right: CGFloat {
            size.width - margin
        }

        func point(
            forward: Double,
            lateral: Double
        ) -> CGPoint {

            CGPoint(
                x: x(lateral),
                y: y(forward)
            )

        }

        func x(_ metres: Double) -> CGFloat {

            let fraction = (metres + maxLateral) / (maxLateral * 2)

            return left + CGFloat(fraction) * (right - left)

        }

        func y(_ metres: Double) -> CGFloat {

            let fraction = metres / maxForward

            return bottom - CGFloat(fraction) * (bottom - top)

        }

        func ellipse(
            centre: CGPoint,
            forwardRadius: Double,
            lateralRadius: Double
        ) -> CGRect {

            CGRect(
                x: centre.x - width(for: lateralRadius),
                y: centre.y - height(for: forwardRadius),
                width: width(for: lateralRadius) * 2,
                height: height(for: forwardRadius) * 2
            )

        }

        private func width(for metres: Double) -> CGFloat {

            let scale = (right - left) / CGFloat(maxLateral * 2)

            return CGFloat(metres) * scale

        }

        private func height(for metres: Double) -> CGFloat {

            let scale = (bottom - top) / CGFloat(maxForward)

            return CGFloat(metres) * scale

        }

    }

    var landingPoint: CGPoint {

        CGPoint(
            x: club.p50Lateral,
            y: club.p50Forward
        )

    }

}

// MARK: - Drawing

private extension DispersionView {
    

    func drawTargetLine(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        var path = Path()

        path.move(
            to: CGPoint(
                x: projection.x(0),
                y: projection.top
            )
        )

        path.addLine(
            to: CGPoint(
                x: projection.x(0),
                y: projection.bottom
            )
        )

        context.stroke(
            path,
            with: .color(.secondary.opacity(0.35)),
            lineWidth: 1
        )

    }

    func draw95PercentEllipse(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        if let axes = principalAxes {

            let path = rotatedEllipsePath(
                axes: axes,
                scale: ninetyFifthChiScale,
                projection: projection
            )

            context.stroke(
                path,
                with: .color(.secondary.opacity(0.35)),
                style: StrokeStyle(
                    lineWidth: 1,
                    dash: [6, 4]
                )
            )

            return

        }

        let centre = projection.point(
            forward: club.p50Forward,
            lateral: club.p50Lateral
        )

        let rect = projection.ellipse(
            centre: centre,
            forwardRadius: club.p95Forward - club.p50Forward,
            lateralRadius: ninetyFifthLateralRadius
        )

        let ellipse = Path(ellipseIn: rect)

        context.stroke(
            ellipse,
            with: .color(.secondary.opacity(0.35)),
            style: StrokeStyle(
                lineWidth: 1,
                dash: [6, 4]
            )
        )

    }

    func draw50PercentEllipse(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        if let axes = principalAxes {

            let path = rotatedEllipsePath(
                axes: axes,
                scale: 1,
                projection: projection
            )

            context.fill(
                path,
                with: .color(.accentColor.opacity(0.18))
            )

            context.stroke(
                path,
                with: .color(.accentColor.opacity(0.45)),
                lineWidth: 1
            )

            return

        }

        let centre = projection.point(
            forward: club.p50Forward,
            lateral: club.p50Lateral
        )

        let rect = projection.ellipse(
            centre: centre,
            forwardRadius: club.standardDeviationForward,
            lateralRadius: club.standardDeviationLateral
        )

        let ellipse = Path(ellipseIn: rect)

        context.fill(
            ellipse,
            with: .color(.accentColor.opacity(0.18))
        )

        context.stroke(
            ellipse,
            with: .color(.accentColor.opacity(0.45)),
            lineWidth: 1
        )

    }

    func drawLandingPoint(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        let centre = projection.point(
            forward: club.p50Forward,
            lateral: club.p50Lateral
        )

        let dot = CGRect(
            x: centre.x - 4,
            y: centre.y - 4,
            width: 10,
            height: 10
        )

        context.fill(
            Path(ellipseIn: dot),
            with: .color(.accentColor)
        )

    }
    func drawFlag(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        let poleTop = CGPoint(
            x: projection.x(0),
            y: projection.top
        )

        let poleBottom = CGPoint(
            x: projection.x(0),
            y: projection.top + 14
        )

        var pole = Path()

        pole.move(to: poleTop)
        pole.addLine(to: poleBottom)

        context.stroke(
            pole,
            with: .color(.secondary),
            lineWidth: 1.5
        )

        var flag = Path()

        flag.move(to: poleTop)

        flag.addLine(
            to: CGPoint(
                x: poleTop.x + 10,
                y: poleTop.y + 3
            )
        )

        flag.addLine(
            to: CGPoint(
                x: poleTop.x,
                y: poleTop.y + 6
            )
        )

        flag.closeSubpath()

        context.fill(
            flag,
            with: .color(.accentColor)
        )

    }
    func drawDistanceScale(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        let step: Double = maxForward <= 150 ? 25 : 50

        let distances = stride(
            from: step,
            through: maxForward,
            by: step
        )

        for distance in distances {

            let y = projection.y(distance)

            // Tick mark
            var tick = Path()

            tick.move(
                to: CGPoint(
                    x: projection.x(0) - 6,
                    y: y
                )
            )

            tick.addLine(
                to: CGPoint(
                    x: projection.x(0) + 6,
                    y: y
                )
            )

            context.stroke(
                tick,
                with: .color(.secondary.opacity(0.5)),
                lineWidth: 1
            )

            // Label
            context.draw(
                Text("\(Int(distance)) m")
                    .font(.caption2),
                at: CGPoint(
                    x: projection.x(0) + 12,
                    y: y
                ),
                anchor: .leading
            )
        }
        
    }
    func drawLateralScale(
        in context: inout GraphicsContext,
        projection: Projection
    ) {

        let values = stride(
            from: -maxLateral,
            through: maxLateral,
            by: lateralStep
        )

        let y = projection.top + 28

        // Horizontal axis

        var axis = Path()

        axis.move(
            to: CGPoint(
                x: projection.left,
                y: y
            )
        )

        axis.addLine(
            to: CGPoint(
                x: projection.right,
                y: y
            )
        )

        context.stroke(
            axis,
            with: .color(.secondary.opacity(0.35)),
            lineWidth: 1
        )

        for value in values {

            let x = projection.x(value)

            var tick = Path()

            tick.move(
                to: CGPoint(
                    x: x,
                    y: y - 4
                )
            )

            tick.addLine(
                to: CGPoint(
                    x: x,
                    y: y + 4
                )
            )

            context.stroke(
                tick,
                with: .color(.secondary.opacity(0.5)),
                lineWidth: 1
            )

            context.draw(
                Text(
                    value == 0
                    ? "0"
                    : "\(Int(abs(value)))"
                )
                    .font(.caption2),
                at: CGPoint(
                    x: x,
                    y: y - 8
                ),
                anchor: .bottom
            )

        }

    }

}

struct DispersionView_Previews: PreviewProvider {

    static var previews: some View {

        Group {

            DispersionView(

                club: ClubDetail(

                    name: "Driver",
                    shotsRecorded: 189,
                    averageDistance: 208,
                    longestDistance: 276,
                    shortestDistance: 12,
                    averageForward: 208,
                    averageLateral: -2.2,
                    standardDeviationForward: 19,
                    standardDeviationLateral: 24,
                    p50Forward: 208,
                    p50Lateral: 0,
                    p95Forward: 240,
                    p95Lateral: 25,
                    correlationForwardLateral: -0.31

                )

            )
            .previewDisplayName("Driver (rotated)")

            DispersionView(

                club: ClubDetail(

                    name: "Lob Wedge",
                    shotsRecorded: 178,
                    averageDistance: 20,
                    longestDistance: 51,
                    shortestDistance: 0,
                    averageForward: 20,
                    averageLateral: -0.4,
                    standardDeviationForward: 8,
                    standardDeviationLateral: 6,
                    p50Forward: 20,
                    p50Lateral: -0.4,
                    p95Forward: 34,
                    p95Lateral: 11,
                    correlationForwardLateral: -0.03

                )

            )
            .previewDisplayName("Lob Wedge (axis-aligned)")

        }
        .padding()
        .previewLayout(.sizeThatFits)

    }

}

