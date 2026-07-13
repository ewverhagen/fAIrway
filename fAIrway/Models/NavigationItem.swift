import Foundation

enum NavigationItem: String, CaseIterable, Identifiable {

    case home
    case rounds
    case clubs
    case performance
    case insights

    var id: String {
        rawValue
    }

}
