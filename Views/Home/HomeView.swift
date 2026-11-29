
import SwiftUI

// MARK: - Sheet Destination

private enum TodoSheet: Identifiable {

    case add
    case edit(TodoModel)

    var id: String {
        switch self {
        case .add:
            return "add"

        case .edit(let todo):
            return "edit-\(todo.id)"
        }
    }
}

// MARK: - HomeView

struct HomeView: View {

    // MARK: - ViewModels

    @ObservedObject var authViewModel: AuthViewModel

    @StateObject private var viewModel = TodoViewModel()

    // MARK: - States

    @State private var selectedFilter: TodoFilter = .all
    @State private var activeSheet: TodoSheet?
    @State private var showLogoutConfirmation = false

    // MARK: - Filtered Todos

    private var filteredTodos: [TodoModel] {

        let result = viewModel.filteredAndSortedTodos

        switch selectedFilter {

        case .all:
            return result

        case .pending:
            return result.filter { !$0.isCompleted }

        case .completed:
            return result.filter { $0.isCompleted }
        }
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            VStack(spacing: 16) {

                // Statistics

                statisticsSection

                // Deadline Statistics

                deadlineStatisticsSection

                // Completion Rate

                completionRateSection

                // Search

                searchSection

                // Priority Filter

                priorityFilterSection

                // Status Filter

                statusFilterSection

                // Sorting

                sortingSection

                // Todo List Header

                HStack {

                    Text("All Tasks")
                        .font(.headline)

                    Spacer()

                    Text("\(filteredTodos.count) tasks")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Todo List

                if viewModel.isLoading {

                    loadingState

                } else if viewModel.todos.isEmpty {

                    emptyState

                } else if filteredTodos.isEmpty {

                    noResultsState

                } else {

                    List {

                        ForEach(filteredTodos) { todo in
                            todoRow(for: todo)
                        }
                    }
                    .listStyle(.plain)
                    .frame(maxHeight: .infinity)
                }
            }
            .padding()
            .navigationTitle("My TodoList")

            // MARK: - Toolbar

            .toolbar {

                ToolbarItemGroup(placement: .topBarTrailing) {

                    NavigationLink {
                        ProfileView()
                    } label: {

                        Image(systemName: "person.circle")
                            .font(.title2)
                    }
                    .accessibilityLabel("Profile")

                    Button {
                        activeSheet = .add
                    } label: {

                        Image(systemName: "plus")
                            .font(.title2)
                    }
                    .accessibilityLabel("Add new task")

                    Button {
                        showLogoutConfirmation = true
                    } label: {

                        Image(
                            systemName: "rectangle.portrait.and.arrow.right"
                        )
                        .foregroundStyle(.red)
                    }
                    .accessibilityLabel("Logout")
                }
            }

            // MARK: - Logout Confirmation

            .confirmationDialog(
                "Đăng xuất",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {

                Button("Đăng xuất", role: .destructive) {
                    authViewModel.logout()
                }

                Button("Hủy", role: .cancel) { }

            } message: {

                Text("Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?")
            }

            // MARK: - Auth Error

            .alert(
                "Lỗi đăng xuất",
                isPresented: Binding(
                    get: {
                        authViewModel.errorMessage != nil
                    },
                    set: { isPresented in
                        if !isPresented {
                            authViewModel.clearError()
                        }
                    }
                )
            ) {

                Button("OK", role: .cancel) {
                    authViewModel.clearError()
                }

            } message: {

                Text(authViewModel.errorMessage ?? "")
            }

            // MARK: - Todo Error

            .alert(
                "Thông báo",
                isPresented: Binding(
                    get: {
                        viewModel.errorMessage != nil
                    },
                    set: { isPresented in
                        if !isPresented {
                            viewModel.errorMessage = nil
                        }
                    }
                )
            ) {

                Button("OK", role: .cancel) {
                    viewModel.errorMessage = nil
                }

            } message: {

                Text(viewModel.errorMessage ?? "")
            }

            // MARK: - Fetch Todos

            .task {
                await viewModel.fetchTodos()
            }

            // MARK: - Add / Edit Sheet

            .sheet(item: $activeSheet) { sheet in
                sheetContent(for: sheet)
            }
        }
    }

    // MARK: - Loading State

    private var loadingState: some View {

        VStack(spacing: 12) {

            ProgressView()
                .controlSize(.large)

            Text("Loading tasks...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Empty State

    private var emptyState: some View {

        ContentUnavailableView {

            Label(
                "No Tasks Yet",
                systemImage: "checkmark.circle"
            )

        } description: {

            Text("Start by adding your first task.")

        } actions: {

            Button {
                activeSheet = .add
            } label: {

                Label(
                    "Add New Task",
                    systemImage: "plus"
                )
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - No Results State

    private var noResultsState: some View {

        ContentUnavailableView.search(
            text: viewModel.searchText
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Statistics Section

    private var statisticsSection: some View {

        HStack(spacing: 12) {

            statisticCard(
                title: "Total",
                count: viewModel.todos.count,
                color: .blue
            )

            statisticCard(
                title: "Completed",
                count: viewModel.completedCount,
                color: .green
            )

            statisticCard(
                title: "Pending",
                count: viewModel.uncompletedCount,
                color: .orange
            )
        }
    }

    // MARK: - Deadline Statistics

    private var deadlineStatisticsSection: some View {

        HStack(spacing: 12) {

            // Overdue

            VStack(alignment: .leading, spacing: 8) {

                Label(
                    "Overdue",
                    systemImage: "exclamationmark.circle.fill"
                )
                .font(.caption)
                .foregroundStyle(.red)

                Text("\(viewModel.overdueCount)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.red)

                Text("Quá hạn")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.red.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Upcoming

            VStack(alignment: .leading, spacing: 8) {

                Label(
                    "Upcoming",
                    systemImage: "calendar"
                )
                .font(.caption)
                .foregroundStyle(.blue)

                Text("\(viewModel.upcomingCount)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.blue)

                Text("Trong 7 ngày tới")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color.blue.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Completion Rate

    private var completionRateSection: some View {

        VStack(alignment: .leading, spacing: 8) {

            HStack {

                Text("Completion Rate")
                    .font(.subheadline)
                    .fontWeight(.medium)

                Spacer()

                Text("\(Int(viewModel.completionRate))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(.green)
            }

            ProgressView(
                value: viewModel.completionRate,
                total: 100
            )
            .tint(.green)
        }
        .padding()
        .background(Color.gray.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Search Section

    private var searchSection: some View {

        HStack {

            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField(
                "Search tasks...",
                text: $viewModel.searchText
            )
            .autocorrectionDisabled()

            if !viewModel.searchText.isEmpty {

                Button {

                    viewModel.searchText = ""

                } label: {

                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Priority Filter

    private var priorityFilterSection: some View {

        HStack {

            Text("Priority")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Picker(
                "Priority",
                selection: $viewModel.selectedPriority
            ) {

                Text("All")
                    .tag(nil as TodoPriority?)

                ForEach(TodoPriority.allCases) { priority in

                    Text(priority.title)
                        .tag(Optional(priority))
                }
            }
            .pickerStyle(.menu)
        }
    }

    // MARK: - Status Filter

    private var statusFilterSection: some View {

        Picker(
            "Filter",
            selection: $selectedFilter
        ) {

            ForEach(TodoFilter.allCases) { filter in

                Text(filter.rawValue)
                    .tag(filter)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Sorting Section

    private var sortingSection: some View {

        HStack {

            Text("Sort by Due Date")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()

            Menu {

                Button {

                    viewModel.sortByDueDate = true

                } label: {

                    if viewModel.sortByDueDate {

                        Label(
                            "Nearest First",
                            systemImage: "checkmark"
                        )

                    } else {

                        Text("Nearest First")
                    }
                }

                Button {

                    viewModel.sortByDueDate = false

                } label: {

                    if !viewModel.sortByDueDate {

                        Label(
                            "Farthest First",
                            systemImage: "checkmark"
                        )

                    } else {

                        Text("Farthest First")
                    }
                }

            } label: {

                Label(
                    viewModel.sortByDueDate
                        ? "Nearest First"
                        : "Farthest First",
                    systemImage: "arrow.up.arrow.down"
                )
                .font(.subheadline)
                .foregroundStyle(.blue)
            }
        }
    }

    // MARK: - Todo Row

    @ViewBuilder
    private func todoRow(for todo: TodoModel) -> some View {

        HStack(spacing: 12) {

            // Complete Button

            Button {

                Task {
                    await viewModel.toggleTodo(id: todo.id)
                }

            } label: {

                Image(
                    systemName: todo.isCompleted
                        ? "checkmark.circle.fill"
                        : "circle"
                )
                .font(.title2)
                .foregroundStyle(
                    todo.isCompleted ? .green : .secondary
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(
                todo.isCompleted
                    ? "Mark as pending"
                    : "Mark as completed"
            )

            // Todo Information

            VStack(alignment: .leading, spacing: 6) {

                Text(todo.title)
                    .font(.headline)
                    .strikethrough(todo.isCompleted)
                    .foregroundStyle(
                        todo.isCompleted ? .secondary : .primary
                    )

                if !todo.description.isEmpty {

                    Text(todo.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 10) {

                    // Priority

                    Label(
                        todo.priority.title,
                        systemImage: todo.priority.icon
                    )
                    .font(.caption)
                    .foregroundStyle(todo.priority.color)

                    // Due Date

                    if let dueDate = todo.dueDate {

                        Label {

                            Text(
                                dueDate.formatted(
                                    date: .abbreviated,
                                    time: .omitted
                                )
                            )

                        } icon: {

                            Image(systemName: "calendar")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }

                // Overdue Warning

                if isOverdue(todo) {

                    Label(
                        "Overdue",
                        systemImage: "exclamationmark.triangle.fill"
                    )
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.red)
                }
            }

            Spacer(minLength: 4)

            // Edit Button

            Button {

                activeSheet = .edit(todo)

            } label: {

                Image(systemName: "pencil")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit \(todo.title)")
        }

        .padding(.vertical, 6)

        // Swipe to Delete

        .swipeActions(edge: .trailing) {

            Button(role: .destructive) {

                Task {
                    await viewModel.deleteTodo(id: todo.id)
                }

            } label: {

                Label("Delete", systemImage: "trash")
            }
        }
    }

    // MARK: - Check Overdue

    private func isOverdue(_ todo: TodoModel) -> Bool {

        guard let dueDate = todo.dueDate else {
            return false
        }

        let today = Calendar.current.startOfDay(for: Date())

        return !todo.isCompleted && dueDate < today
    }

    // MARK: - Statistic Card

    private func statisticCard(
        title: String,
        count: Int,
        color: Color
    ) -> some View {

        VStack(spacing: 8) {

            Text("\(count)")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Sheet Content

    @ViewBuilder
    private func sheetContent(for sheet: TodoSheet) -> some View {

        switch sheet {

        case .add:

            TodoEditorSheet {

                title, description, priority, dueDate in

                Task {

                    await viewModel.addTodo(
                        title: title,
                        description: description,
                        priority: priority,
                        dueDate: dueDate
                    )
                }
            }

        case .edit(let todo):

            TodoEditorSheet(todo: todo) {

                title, description, priority, dueDate in

                Task {

                    await viewModel.updateTodo(
                        id: todo.id,
                        title: title,
                        description: description,
                        priority: priority,
                        dueDate: dueDate
                    )
                }
            }
        }
    }
}
