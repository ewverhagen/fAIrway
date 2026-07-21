import SwiftUI

enum Design {

    // MARK: - Spacing

    enum Spacing {

        static let xxSmall: CGFloat = 2
        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xLarge: CGFloat = 40
        static let xxLarge: CGFloat = 56

    }

    // MARK: - Layout

    enum Layout {

        static let pagePadding: CGFloat = 40

        static let sectionSpacing: CGFloat = 36

        static let cardSpacing: CGFloat = 32

        static let gridSpacing: CGFloat = 24

        static let maxWidth: CGFloat = 1200

    }

    // MARK: - Corner Radius

    enum Radius {

        static let small: CGFloat = 8

        static let button: CGFloat = 10

        static let card: CGFloat = 12

        static let large: CGFloat = 18

    }

    // MARK: - Dashboard Widget

    enum Widget {

        static let minHeight: CGFloat = 240

        static let headerSpacing: CGFloat = 6

        static let valueSpacing: CGFloat = 4

        static let contentSpacing: CGFloat = 16

        static let sectionSpacing: CGFloat = 18

        static let rowSpacing: CGFloat = 8

    }

    // MARK: - Card

    enum Card {

        static let padding: CGFloat = 20

        static let spacing: CGFloat = 16

        static let shadowRadius: CGFloat = 3

    }

    // MARK: - Row

    enum Row {

        static let height: CGFloat = 38

        static let horizontalPadding: CGFloat = 14

        static let verticalPadding: CGFloat = 6

    }

    // MARK: - Performance

    enum Performance {

        static let cardWidth: CGFloat = 620

        static let columnWidth: CGFloat = 80

    }

    // MARK: - Icons

    enum Icon {

        static let statusDot: CGFloat = 10

    }

    // MARK: - Fonts

    enum Font {

        static let pageTitle = SwiftUI.Font.largeTitle

        static let appTitle = SwiftUI.Font.system(
            size: 42,
            weight: .bold
        )

        static let sectionTitle = SwiftUI.Font.headline

        static let widgetTitle = SwiftUI.Font.title3.weight(.semibold)

        static let subtitle = SwiftUI.Font.title3

        static let headerInfo = SwiftUI.Font.headline

        static let body = SwiftUI.Font.body

        static let caption = SwiftUI.Font.subheadline

        static let footnote = SwiftUI.Font.footnote

        static let metric = SwiftUI.Font.system(
            size: 48,
            weight: .bold
        )

        static let largeMetric = SwiftUI.Font.system(
            size: 60,
            weight: .bold
        )

        static let heroMetric = SwiftUI.Font.system(
            size: 72,
            weight: .bold
        )

        static let monospaced = SwiftUI.Font.system(
            .body,
            design: .monospaced
        )

    }

    // MARK: - Colors

    enum Color {

        static let cardBackground =
            SwiftUI.Color(nsColor: .controlBackgroundColor)

        static let subtleBackground =
            SwiftUI.Color.primary.opacity(0.03)

        static let secondaryText =
            SwiftUI.Color.secondary

        static let tertiaryText =
            SwiftUI.Color.secondary.opacity(0.7)

        static let divider =
            SwiftUI.Color.primary.opacity(0.08)

        static let selectedBackground =
            SwiftUI.Color.accentColor.opacity(0.18)

        static let selectedBorder =
            SwiftUI.Color.accentColor.opacity(0.35)

        static let positive =
            SwiftUI.Color.green

        static let negative =
            SwiftUI.Color.red

        static let neutral =
            SwiftUI.Color.orange

        static let warning =
            SwiftUI.Color.yellow

        static let info =
            SwiftUI.Color.blue

        static let focus =
            SwiftUI.Color.accentColor

    }

}
