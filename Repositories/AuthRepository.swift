import Foundation
import FirebaseAuth

struct AuthRepository {

    func register(
        email: String,
        password: String
    ) async throws {

        try await Auth.auth().createUser(
            withEmail: email,
            password: password
        )
    }

    func login(
        email: String,
        password: String
    ) async throws {

        try await Auth.auth().signIn(
            withEmail: email,
            password: password
        )
    }

    func logout() throws {
        try Auth.auth().signOut()
    }

    // Theo dõi trạng thái đăng nhập
    func addAuthStateListener(
        listener: @escaping (FirebaseAuth.User?) -> Void
    ) -> AuthStateDidChangeListenerHandle {

        return Auth.auth().addStateDidChangeListener {
            _, user in

            listener(user)
        }
    }
}
