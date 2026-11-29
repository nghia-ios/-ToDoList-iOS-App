import SwiftUI

struct RegisterView: View {

    @ObservedObject var viewModel: AuthViewModel

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {

        VStack(spacing: 20) {

            Text("Tạo tài khoản")
                .font(.largeTitle)
                .bold()

            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Mật khẩu", text: $password)
                .textFieldStyle(.roundedBorder)

            SecureField(
                "Xác nhận mật khẩu",
                text: $confirmPassword
            )
            .textFieldStyle(.roundedBorder)

            Button("Đăng ký") {

                Task {

                    guard password == confirmPassword else {

                        viewModel.errorMessage =
                            "Mật khẩu xác nhận không khớp."

                        return
                    }

                    guard password.count >= 6 else {

                        viewModel.errorMessage =
                            "Mật khẩu cần ít nhất 6 ký tự."

                        return
                    }

                    await viewModel.register(
                        email: email,
                        password: password
                    )
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(email.isEmpty || password.isEmpty)

            if let error = viewModel.errorMessage {

                Text(error)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Đăng ký")
        .navigationBarTitleDisplayMode(.inline)
    }
}
