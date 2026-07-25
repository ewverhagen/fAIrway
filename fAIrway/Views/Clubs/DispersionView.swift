import SwiftUI

struct DispersionView: View {

    let club: ClubDetail

    private var maxForward: Double {

        max(
            100,
            ceil((club.p95Forward + 20) / 25) * 25
        )

    }

    private var maxLateral: Double {

        max(
            15,
            ceil((club.p95Lateral + 5) / 5) * 5
        )
        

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

        let centre = projection.point(
            forward: club.p50Forward,
            lateral: club.p50Lateral
        )

        let rect = projection.ellipse(
            centre: centre,
            forwardRadius: club.p95Forward - club.p50Forward,
            lateralRadius: club.p95Lateral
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

        DispersionView(

            club: ClubDetail(

                name: "Driver",
                shotsRecorded: 87,
                averageDistance: 208,
                longestDistance: 255,
                shortestDistance: 182,
                averageForward: 210,
                averageLateral: -2.3,
                standardDeviationForward: 14,
                standardDeviationLateral: 11,
                p50Forward: 208,
                p50Lateral: -1.8,
                p95Forward: 236,
                p95Lateral: 24

            )

        )
        .padding()
        .previewLayout(.sizeThatFits)

    }

}
