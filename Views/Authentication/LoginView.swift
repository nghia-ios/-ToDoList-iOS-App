import SwiftUI

struct LoginView: View {

    @ObservedObject var viewModel: AuthViewModel

    @State private var email = ""
    @State private var password = ""

    var body: some View {

        VStack(spacing: 20) {

            Image(systemName: "checklist")
                .font(.system(size: 60))
                .foregroundStyle(.blue)

            Text("ToDoList App")
                .font(.largeTitle)
                .bold()

            Text("Đăng nhập để quản lý công việc")
                .foregroundStyle(.secondary)

            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Mật khẩu", text: $password)
                .textFieldStyle(.roundedBorder)

            Button("Đăng nhập") {

                Task {

                    await viewModel.login(
                        email: email,
                        password: password
                    )
                }
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .disabled(email.isEmpty || password.isEmpty)

            if let error = viewModel.errorMessage {

                Text(error)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            NavigationLink(
                "Chưa có tài khoản? Đăng ký"
            ) {

                RegisterView(viewModel: viewModel)
            }

        }
        .padding()
    }
}
