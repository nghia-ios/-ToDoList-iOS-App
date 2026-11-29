
import SwiftUI

struct TodoRowView: View {

    let todo: Todo
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(spacing: 12) {

            Button(action: onToggle) {
                Image(
                    systemName: todo.isCompleted
                    ? "checkmark.circle.fill"
                    : "circle"
                )
                .font(.title2)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 5) {

                Text(todo.title)
                    .font(.headline)
                    .strikethrough(todo.isCompleted)

                Text(todo.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button(action: onEdit) {
                Image(systemName: "pencil")
                    .foregroundStyle(.blue)
            }
            .buttonStyle(.plain)

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 6)
    }
}
