
import Foundation
import FirebaseFirestore

final class FirestoreService {

    // MARK: - Properties

    private let db = Firestore.firestore()
    private let collectionName = "todos"

    private var todosCollection: CollectionReference {
        db.collection(collectionName)
    }

    // MARK: - Add Todo

    func addTodo(_ todo: TodoModel) async throws {

        let document = todosCollection.document(todo.id)

        try await document.setData(
            encode(todo)
        )
    }

    // MARK: - Fetch Todos

    func fetchTodos(userId: String) async throws -> [TodoModel] {

        let snapshot = try await todosCollection
            .whereField("userId", isEqualTo: userId)
            .getDocuments()

        return try snapshot.documents.map { document in
            try decode(document)
        }
    }

    // MARK: - Update Todo

    func updateTodo(_ todo: TodoModel) async throws {

        let document = todosCollection.document(todo.id)

        try await document.updateData(
            encode(todo)
        )
    }

    // MARK: - Delete Todo

    func deleteTodo(id: String) async throws {

        let document = todosCollection.document(id)

        try await document.delete()
    }

    // MARK: - Delete Completed Todos

    func deleteCompletedTodos(
        _ todos: [TodoModel]
    ) async throws {

        guard !todos.isEmpty else {
            return
        }

        // Firestore batch supports up to 500 writes.

        for chunk in stride(
            from: 0,
            to: todos.count,
            by: 500
        ) {

            let endIndex = min(chunk + 500, todos.count)

            let batch = db.batch()

            for todo in todos[chunk..<endIndex] {

                let document = todosCollection.document(todo.id)

                batch.deleteDocument(document)
            }

            try await batch.commit()
        }
    }

    // MARK: - Encode Todo

    private func encode(_ todo: TodoModel) -> [String: Any] {

        var data: [String: Any] = [

            "id": todo.id,

            "title": todo.title,

            "description": todo.description,

            "isCompleted": todo.isCompleted,

            "userId": todo.userId,

            "createdAt": Timestamp(date: todo.createdAt),

            "priority": todo.priority.rawValue
        ]

        if let dueDate = todo.dueDate {

            data["dueDate"] = Timestamp(date: dueDate)

        } else {

            data["dueDate"] = NSNull()
        }

        return data
    }

    // MARK: - Decode Todo

    private func decode(
        _ document: QueryDocumentSnapshot
    ) throws -> TodoModel {

        let data = document.data()

        guard
            let title = data["title"] as? String,
            let userId = data["userId"] as? String
        else {

            throw FirestoreServiceError.invalidTodoData
        }

        let description = data["description"] as? String ?? ""

        let isCompleted = data["isCompleted"] as? Bool ?? false

        let createdAt = (
            data["createdAt"] as? Timestamp
        )?.dateValue() ?? Date()

        let priorityRawValue = data["priority"] as? String ?? "medium"

        guard let priority = TodoPriority(
            rawValue: priorityRawValue
        ) else {

            throw FirestoreServiceError.invalidPriority
        }

        let dueDate = (
            data["dueDate"] as? Timestamp
        )?.dateValue()

        return TodoModel(
            id: document.documentID,
            title: title,
            description: description,
            isCompleted: isCompleted,
            userId: userId,
            createdAt: createdAt,
            priority: priority,
            dueDate: dueDate
        )
    }
}

// MARK: - Firestore Service Error

enum FirestoreServiceError: LocalizedError {

    case invalidTodoData
    case invalidPriority

    var errorDescription: String? {

        switch self {

        case .invalidTodoData:
            return "Dữ liệu công việc trên Firestore không hợp lệ."

        case .invalidPriority:
            return "Mức độ ưu tiên của công việc không hợp lệ."
        }
    }
}
