
import SwiftUI
import FirebaseAuth

struct ProfileView: View {

    @EnvironmentObject var authViewModel: AuthViewModel

    private var currentUser: User? {
        Auth.auth().currentUser
    }

    var body: some View {

        VStack(spacing: 20) {

            // MARK: - Avatar

            Image(systemName: "person.crop.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundStyle(.blue)

            // MARK: - User Information

            Text(currentUser?.displayName ?? "Chưa cập nhật tên")
                .font(.title2)
                .bold()

            VStack(spacing: 8) {

                Text("Email")
                    .font(.headline)

                Text(currentUser?.email ?? "Không có email")
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            
            NavigationLink {

                EditProfileView()

            } label: {

                Label("Chỉnh sửa hồ sơ", systemImage: "pencil")
            }

            // MARK: - Account Information

            VStack(alignment: .leading, spacing: 12) {

                Text("Thông tin tài khoản")
                    .font(.headline)

                Text("UID:")
                    .bold()

                Text(currentUser?.uid ?? "Không có UID")
                    .font(.caption)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(.gray.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Spacer()

            
        }
        .padding()
        .navigationTitle("Hồ sơ")
    }
}
