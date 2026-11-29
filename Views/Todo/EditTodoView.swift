
import SwiftUI

struct EditTodoView: View {

    let todo: Todo
    let onSave: (String, String) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var title: String
    @State private var description: String

    init(
        todo: Todo,
        onSave: @escaping (String, String) -> Void
    ) {
        self.todo = todo
        self.onSave = onSave

        _title = State(initialValue: todo.title)
        _description = State(initialValue: todo.description)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Thông tin công việc") {

                    TextField("Tên công việc", text: $title)

                    TextField(
                        "Mô tả",
                        text: $description,
                        axis: .vertical
                    )
                    .lineLimit(3...5)
                }
            }
            .navigationTitle("Chỉnh sửa Todo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Hủy") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        onSave(title, description)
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
