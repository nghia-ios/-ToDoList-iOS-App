
import SwiftUI

struct EditProfileView: View {

    @EnvironmentObject var authViewModel: AuthViewModel

    @Environment(\.dismiss) private var dismiss

    @State private var displayName = ""

    @State private var isLoading = false

    var body: some View {

        NavigationStack {

            Form {

                Section("Thông tin cá nhân") {

                    TextField("Nhập họ tên", text: $displayName)
                }

                Section {

                    Button("Lưu thay đổi") {

                        Task {

                            isLoading = true

                            await authViewModel.updateDisplayName(
                                name: displayName
                            )

                            isLoading = false

                            if authViewModel.errorMessage == nil {
                                dismiss()
                            }
                        }
                    }
                    .disabled(
                        displayName.trimmingCharacters(
                            in: .whitespaces
                        ).isEmpty || isLoading
                    )
                }
            }
            .navigationTitle("Chỉnh sửa hồ sơ")
            .onAppear {
                displayName = authViewModel.user?.displayName ?? ""
            }
        }
    }
}
