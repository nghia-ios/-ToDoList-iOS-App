
import Foundation
import FirebaseFirestore
import SwiftUI

// MARK: - Todo Priority

enum TodoPriority: String, Codable, CaseIterable, Identifiable {

    case low
    case medium
    case high

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .low:
            return "Thấp"
        case .medium:
            return "Trung bình"
        case .high:
            return "Cao"
        }
    }
}

// MARK: - Todo Model

struct TodoModel: Identifiable, Codable {

    var id: String
    var title: String
    var description: String
    var isCompleted: Bool
    var userId: String
    var createdAt: Date
    var priority: TodoPriority
    var dueDate: Date?

    // MARK: - Initializer

    init(
        id: String = UUID().uuidString,
        title: String,
        description: String,
        isCompleted: Bool,
        userId: String,
        createdAt: Date = Date(),
        priority: TodoPriority = .medium,
        dueDate: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.userId = userId
        self.createdAt = createdAt
        self.priority = priority
        self.dueDate = dueDate
    }

    // MARK: - Coding Keys

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case isCompleted
        case userId
        case createdAt
        case priority
        case dueDate
    }

    // MARK: - Custom Decoder

    init(from decoder: Decoder) throws {

        let container = try decoder.container(
            keyedBy: CodingKeys.self
        )

        id = try container.decodeIfPresent(
            String.self,
            forKey: .id
        ) ?? UUID().uuidString

        title = try container.decode(
            String.self,
            forKey: .title
        )

        description = try container.decode(
            String.self,
            forKey: .description
        )

        isCompleted = try container.decode(
            Bool.self,
            forKey: .isCompleted
        )

        userId = try container.decode(
            String.self,
            forKey: .userId
        )

        createdAt = try container.decodeIfPresent(
            Date.self,
            forKey: .createdAt
        ) ?? Date()

        priority = try container.decodeIfPresent(
            TodoPriority.self,
            forKey: .priority
        ) ?? .medium

        dueDate = try container.decodeIfPresent(
            Date.self,
            forKey: .dueDate
        )
    }
}

extension TodoPriority {

    var color: Color {
        switch self {
        case .low:
            return .green

        case .medium:
            return .orange

        case .high:
            return .red
        }
    }

    var icon: String {
        switch self {
        case .low:
            return "arrow.down.circle.fill"

        case .medium:
            return "minus.circle.fill"

        case .high:
            return "arrow.up.circle.fill"
        }
    }
}
