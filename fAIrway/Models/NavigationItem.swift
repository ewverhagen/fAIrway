import Foundation

enum NavigationItem: String, CaseIterable, Identifiable {

    case home
    case rounds
    case clubs
    case performance
    case insights
    case courses
    case settings

    var id: String {
        rawValue
    }

}

