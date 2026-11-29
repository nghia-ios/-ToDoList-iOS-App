
import Foundation

enum TodoSort: String, CaseIterable, Identifiable {

    case newest = "Newest"
    case oldest = "Oldest"
    case ascending = "A - Z"
    case descending = "Z - A"

    var id: String {
        rawValue
    }
}
