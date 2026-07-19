import SwiftUI

enum Design {

    // MARK: - Spacing

    enum Spacing {

        static let xSmall: CGFloat = 4
        static let small: CGFloat = 8
        static let medium: CGFloat = 16
        static let large: CGFloat = 24
        static let xLarge: CGFloat = 40

    }

    // MARK: - Corner Radius

    enum Radius {

        static let card: CGFloat = 12
        static let button: CGFloat = 10

    }

    // MARK: - Card

    enum Card {

        static let padding: CGFloat = 20

    }

    // MARK: - Fonts

    enum Font {

        static let pageTitle = SwiftUI.Font.largeTitle

        static let sectionTitle = SwiftUI.Font.headline

        static let body = SwiftUI.Font.body

        static let caption = SwiftUI.Font.subheadline

        static let metric = SwiftUI.Font.system(
            size: 48,
            weight: .bold
        )

    }

    // MARK: - Colors

    enum Color {

        static let cardBackground =
            SwiftUI.Color(nsColor: .controlBackgroundColor)

        static let secondaryText =
            SwiftUI.Color.secondary

        static let selectedBackground =
            SwiftUI.Color.accentColor.opacity(0.18)

        static let selectedBorder =
            SwiftUI.Color.accentColor.opacity(0.35)

    }
  
    // MARK: - Row
    
    enum Row {

        static let height: CGFloat = 38

        static let horizontalPadding: CGFloat = 14

        static let verticalPadding: CGFloat = 6

    }
}
