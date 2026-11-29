
import Foundation

enum TodoFilter: String, CaseIterable, Identifiable {

    case all = "All"
    case pending = "Pending"
    case completed = "Completed"

    var id: String {
        rawValue
    }
}
