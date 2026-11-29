
import SwiftUI

struct TodoEditorSheet: View {

    // MARK: - Properties

    let todo: TodoModel?

    let onSave: (
        String,
        String,
        TodoPriority,
        Date?
    ) -> Void

    @Environment(\.dismiss) private var dismiss

    // MARK: - State

    @State private var title = ""
    @State private var description = ""

    @State private var priority: TodoPriority = .medium

    @State private var hasDueDate = false
    @State private var dueDate = Date()

    // MARK: - Initializer

    init(
        todo: TodoModel? = nil,
        onSave: @escaping (
            String,
            String,
            TodoPriority,
            Date?
        ) -> Void
    ) {
        self.todo = todo
        self.onSave = onSave

        _title = State(initialValue: todo?.title ?? "")
        _description = State(initialValue: todo?.description ?? "")

        _priority = State(
            initialValue: todo?.priority ?? .medium
        )

        _hasDueDate = State(
            initialValue: todo?.dueDate != nil
        )

        _dueDate = State(
            initialValue: todo?.dueDate ?? Date()
        )
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            Form {

                // MARK: - Basic Information

                Section("Thông tin công việc") {

                    TextField(
                        "Tên công việc",
                        text: $title
                    )

                    TextField(
                        "Mô tả",
                        text: $description,
                        axis: .vertical
                    )
                    .lineLimit(3...5)
                }

                // MARK: - Priority

                Section("Độ ưu tiên") {

                    Picker(
                        "Mức độ ưu tiên",
                        selection: $priority
                    ) {

                        ForEach(TodoPriority.allCases) { item in

                            Text(item.title)
                                .tag(item)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // MARK: - Due Date

                Section("Hạn hoàn thành") {

                    Toggle(
                        "Đặt hạn hoàn thành",
                        isOn: $hasDueDate
                    )

                    if hasDueDate {

                        DatePicker(
                            "Chọn ngày",
                            selection: $dueDate,
                            in: Date()...,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .navigationTitle(
                todo == nil ? "Thêm công việc" : "Sửa công việc"
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {

                    Button("Hủy") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {

                    Button("Lưu") {

                        let trimmedTitle = title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        guard !trimmedTitle.isEmpty else {
                            return
                        }

                        onSave(
                            trimmedTitle,
                            description,
                            priority,
                            hasDueDate ? dueDate : nil
                        )

                        dismiss()
                    }
                    .disabled(
                        title.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
    }
}
