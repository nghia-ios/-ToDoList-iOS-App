import SwiftUI

struct DeadlineSummaryView: View {

    let overdueCount: Int
    let upcomingCount: Int

    var body: some View {

        VStack(alignment: .leading, spacing: 16) {

            Text("Deadline Overview")
                .font(.headline)

            HStack(spacing: 12) {

                summaryCard(
                    title: "Overdue",
                    count: overdueCount,
                    color: .red,
                    icon: "exclamationmark.circle.fill"
                )

                summaryCard(
                    title: "Upcoming",
                    count: upcomingCount,
                    color: .green,
                    icon: "calendar"
                )
            }
        }
    }

    private func summaryCard(
        title: String,
        count: Int,
        color: Color,
        icon: String
    ) -> some View {

        VStack(alignment: .leading, spacing: 10) {

            Label(title, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(color)

            Text("\(count)")
                .font(.system(size: 30, weight: .bold))

            Text("Tasks")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
