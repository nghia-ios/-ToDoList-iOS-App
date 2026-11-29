
import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published var isLoggedIn = false
    @Published var isCheckingAuth = true
    @Published var errorMessage: String?
    @Published var user: FirebaseAuth.User?

    // MARK: - Dependencies

    private let repository: AuthRepository

    private var authStateHandle: AuthStateDidChangeListenerHandle?

    // MARK: - Initializer

    init(
        repository: AuthRepository = AuthRepository()
    ) {

        self.repository = repository

        authStateHandle = repository.addAuthStateListener {

            [weak self] user in

            Task { @MainActor in

                self?.user = user

                self?.isLoggedIn = user != nil

                self?.isCheckingAuth = false
            }
        }
    }

    // MARK: - Deinit

    deinit {

        if let authStateHandle {
            Auth.auth().removeStateDidChangeListener(authStateHandle)
        }
    }

    // MARK: - Register

    func register(
        email: String,
        password: String
    ) async {

        do {

            errorMessage = nil

            try await repository.register(
                email: email,
                password: password
            )

            print("REGISTER SUCCESS!")

        } catch {

            let nsError = error as NSError

            print("========== REGISTER ERROR ==========")
            print("Description:", error.localizedDescription)
            print("Domain:", nsError.domain)
            print("Code:", nsError.code)
            print("UserInfo:", nsError.userInfo)
            print("====================================")

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Login

    func login(
        email: String,
        password: String
    ) async {

        do {

            errorMessage = nil

            try await repository.login(
                email: email,
                password: password
            )

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Logout

    func logout() {

        do {

            errorMessage = nil

            try repository.logout()

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Update Display Name

    func updateDisplayName(name: String) async {

        errorMessage = nil

        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {

            errorMessage = "Tên không được để trống."

            return
        }

        guard let currentUser = Auth.auth().currentUser else {

            errorMessage = "Bạn chưa đăng nhập."

            return
        }

        let changeRequest = currentUser.createProfileChangeRequest()

        changeRequest.displayName = trimmedName

        do {

            try await changeRequest.commitChanges()

            // Cập nhật thông tin người dùng
            user = Auth.auth().currentUser

            print("UPDATE DISPLAY NAME SUCCESS!")

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Clear Error

    func clearError() {

        errorMessage = nil
    }
}
