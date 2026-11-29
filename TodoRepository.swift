
import Foundation
import FirebaseAuth

final class TodoRepository {

    // MARK: - Properties

    private let auth = Auth.auth()

    private let firestoreService: FirestoreService

    // MARK: - Initializer

    init(
        firestoreService: FirestoreService = FirestoreService()
    ) {

        self.firestoreService = firestoreService
    }

    // MARK: - Current User ID

    private var currentUserId: String {

        get throws {

            guard let userId = auth.currentUser?.uid else {

                throw TodoRepositoryError.notAuthenticated
            }

            return userId
        }
    }

    // MARK: - Add Todo

    func addTodo(
        title: String,
        description: String,
        priority: TodoPriority,
        dueDate: Date?
    ) async throws -> TodoModel {

        let userId = try currentUserId

        let todo = TodoModel(
            title: title,
            description: description,
            isCompleted: false,
            userId: userId,
            priority: priority,
            dueDate: dueDate
        )

        try await firestoreService.addTodo(todo)

        return todo
    }

    // MARK: - Fetch Todos

    func fetchTodos() async throws -> [TodoModel] {

        let userId = try currentUserId

        return try await firestoreService.fetchTodos(
            userId: userId
        )
    }

    // MARK: - Update Todo

    func updateTodo(_ todo: TodoModel) async throws {

        let userId = try currentUserId

        guard todo.userId == userId else {

            throw TodoRepositoryError.unauthorized
        }

        try await firestoreService.updateTodo(todo)
    }

    // MARK: - Delete Todo

    func deleteTodo(id: String) async throws {

        _ = try currentUserId

        try await firestoreService.deleteTodo(id: id)
    }

    // MARK: - Delete Completed Todos

    func deleteCompletedTodos(
        _ todos: [TodoModel]
    ) async throws {

        let userId = try currentUserId

        let completedTodos = todos.filter {
            $0.isCompleted && $0.userId == userId
        }

        guard completedTodos.count == todos.count else {

            throw TodoRepositoryError.unauthorized
        }

        try await firestoreService.deleteCompletedTodos(
            completedTodos
        )
    }
}

// MARK: - Repository Error

enum TodoRepositoryError: LocalizedError {

    case notAuthenticated
    case unauthorized

    var errorDescription: String? {

        switch self {

        case .notAuthenticated:
            return "Bạn cần đăng nhập để thực hiện chức năng này."

        case .unauthorized:
            return "Bạn không có quyền thực hiện thao tác này."
        }
    }
}
