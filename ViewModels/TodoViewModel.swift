
import Foundation
import Combine

@MainActor
final class TodoViewModel: ObservableObject {

    // MARK: - Properties

    @Published private(set) var todos: [TodoModel] = []
    @Published var errorMessage: String?
    @Published private(set) var isLoading = false

    @Published var selectedPriority: TodoPriority? = nil
    @Published var sortByDueDate = true
    @Published var searchText = ""

    private let repository: TodoRepository

    private var processingTodoIDs: Set<String> = []
    private var isDeletingCompleted = false

    // MARK: - Initializer

    init(repository: TodoRepository = TodoRepository()) {
        self.repository = repository
    }

    // MARK: - Filter & Sort

    var filteredAndSortedTodos: [TodoModel] {
        processTodos(keyword: searchText)
    }

    private func processTodos(keyword: String) -> [TodoModel] {

        var result = todos

        let trimmedKeyword = keyword.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // Search

        if !trimmedKeyword.isEmpty {
            result = result.filter { todo in
                todo.title.localizedCaseInsensitiveContains(trimmedKeyword)
                || todo.description.localizedCaseInsensitiveContains(trimmedKeyword)
            }
        }

        // Filter by priority

        if let priority = selectedPriority {
            result = result.filter {
                $0.priority == priority
            }
        }

        // Sort by due date

        result.sort { first, second in

            switch (first.dueDate, second.dueDate) {

            case let (.some(date1), .some(date2)):

                if date1 == date2 {
                    return first.createdAt < second.createdAt
                }

                return sortByDueDate
                    ? date1 < date2
                    : date1 > date2

            case (.some, .none):
                return true

            case (.none, .some):
                return false

            case (.none, .none):
                return first.createdAt < second.createdAt
            }
        }

        return result
    }

    // MARK: - Add Todo

    func addTodo(
        title: String,
        description: String = "",
        priority: TodoPriority = .medium,
        dueDate: Date? = nil
    ) async {

        let trimmedTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedDescription = description.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedTitle.isEmpty else {
            errorMessage = "Tiêu đề công việc không được để trống."
            return
        }

        do {
            let todo = try await repository.addTodo(
                title: trimmedTitle,
                description: trimmedDescription,
                priority: priority,
                dueDate: dueDate
            )

            if !todos.contains(where: { $0.id == todo.id }) {
                todos.insert(todo, at: 0)
            }

            print("Add Todo successfully")

        } catch {
            errorMessage = error.localizedDescription
            print("Add Todo error: \(error.localizedDescription)")
        }
    }

    // MARK: - Update Todo

    func updateTodo(
        id: String,
        title: String,
        description: String,
        priority: TodoPriority? = nil,
        dueDate: Date? = nil
    ) async {

        let trimmedTitle = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedDescription = description.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedTitle.isEmpty else {
            errorMessage = "Tiêu đề công việc không được để trống."
            return
        }

        guard processingTodoIDs.insert(id).inserted else {
            return
        }

        defer {
            processingTodoIDs.remove(id)
        }

        guard var updatedTodo = todos.first(where: {
            $0.id == id
        }) else {
            return
        }

        updatedTodo.title = trimmedTitle
        updatedTodo.description = trimmedDescription

        if let priority {
            updatedTodo.priority = priority
        }

        updatedTodo.dueDate = dueDate

        do {
            try await repository.updateTodo(updatedTodo)

            guard let index = todos.firstIndex(where: {
                $0.id == id
            }) else {
                return
            }

            todos[index] = updatedTodo

            print("Update Todo successfully")

        } catch {
            errorMessage = error.localizedDescription
            print("Update Todo error: \(error.localizedDescription)")
        }
    }

    // MARK: - Delete Todo

    func deleteTodo(id: String) async {

        guard processingTodoIDs.insert(id).inserted else {
            return
        }

        defer {
            processingTodoIDs.remove(id)
        }

        do {
            try await repository.deleteTodo(id: id)

            todos.removeAll {
                $0.id == id
            }

            print("Delete Todo successfully: \(id)")

        } catch {
            errorMessage = error.localizedDescription
            print("Delete Todo error: \(error.localizedDescription)")
        }
    }

    // MARK: - Toggle Todo

    func toggleTodo(id: String) async {

        guard processingTodoIDs.insert(id).inserted else {
            return
        }

        defer {
            processingTodoIDs.remove(id)
        }

        guard let index = todos.firstIndex(where: {
            $0.id == id
        }) else {
            return
        }

        let oldTodo = todos[index]
        var updatedTodo = oldTodo

        updatedTodo.isCompleted.toggle()

        do {
            try await repository.updateTodo(updatedTodo)

            guard let currentIndex = todos.firstIndex(where: {
                $0.id == id
            }) else {
                return
            }

            todos[currentIndex] = updatedTodo

            print("Old status: \(oldTodo.isCompleted)")
            print("New status: \(updatedTodo.isCompleted)")

        } catch {
            errorMessage = error.localizedDescription
            print("Toggle error: \(error.localizedDescription)")
        }
    }

    // MARK: - Delete Completed Todos

    func deleteCompletedTodos() async {

        guard !isDeletingCompleted else {
            return
        }

        let completedTodos = todos.filter {
            $0.isCompleted
        }

        guard !completedTodos.isEmpty else {
            return
        }

        isDeletingCompleted = true

        defer {
            isDeletingCompleted = false
        }

        do {
            try await repository.deleteCompletedTodos(completedTodos)

            let deletedIDs = Set(completedTodos.map(\.id))

            todos.removeAll {
                deletedIDs.contains($0.id)
            }

            print("Delete completed Todos successfully")

        } catch {
            errorMessage = error.localizedDescription
            print("Delete completed error: \(error.localizedDescription)")
        }
    }

    // MARK: - Fetch Todos

    func fetchTodos() async {

        guard !isLoading else {
            return
        }

        isLoading = true

        defer {
            isLoading = false
        }

        do {
            todos = try await repository.fetchTodos()

            print("Fetch Todos successfully")

        } catch {
            errorMessage = error.localizedDescription
            print("Fetch Todos error: \(error.localizedDescription)")
        }
    }

    // MARK: - Search

    func searchTodos(keyword: String) -> [TodoModel] {
        processTodos(keyword: keyword)
    }

    // MARK: - Statistics

    var completedCount: Int {
        todos.filter {
            $0.isCompleted
        }.count
    }

    var uncompletedCount: Int {
        todos.filter {
            !$0.isCompleted
        }.count
    }

    var completionRate: Double {
        guard !todos.isEmpty else {
            return 0
        }

        return Double(completedCount) / Double(todos.count) * 100
    }

    // MARK: - Deadline Management

    private var startOfToday: Date {
        Calendar.current.startOfDay(for: Date())
    }

    // Overdue Todos

    var overdueTodos: [TodoModel] {

        todos.filter { todo in

            guard let dueDate = todo.dueDate else {
                return false
            }

            return !todo.isCompleted && dueDate < startOfToday
        }
        .sorted {
            ($0.dueDate ?? .distantFuture) <
            ($1.dueDate ?? .distantFuture)
        }
    }

    // Upcoming Todos: Today + next 7 days

    var upcomingTodos: [TodoModel] {

        let calendar = Calendar.current

        guard let endDate = calendar.date(
            byAdding: .day,
            value: 8,
            to: startOfToday
        ) else {
            return []
        }

        return todos.filter { todo in

            guard let dueDate = todo.dueDate else {
                return false
            }

            return !todo.isCompleted
                && dueDate >= startOfToday
                && dueDate < endDate
        }
        .sorted {
            ($0.dueDate ?? .distantFuture) <
            ($1.dueDate ?? .distantFuture)
        }
    }

    var overdueCount: Int {
        overdueTodos.count
    }

    var upcomingCount: Int {
        upcomingTodos.count
    }
}
