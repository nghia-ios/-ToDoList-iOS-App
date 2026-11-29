
import SwiftUI

struct ContentView: View {

    @StateObject private var authViewModel = AuthViewModel()

    var body: some View {

        Group {

            if authViewModel.isCheckingAuth {

                VStack(spacing: 12) {

                    ProgressView()

                    Text("Đang kiểm tra tài khoản...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            } else if authViewModel.isLoggedIn {

                HomeView(
                    authViewModel: authViewModel
                )

            } else {

                NavigationStack {

                    LoginView(
                        viewModel: authViewModel
                    )
                }
            }
        }
        .environmentObject(authViewModel)
    }
}
