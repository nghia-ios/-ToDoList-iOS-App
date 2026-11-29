
import Foundation

struct PasswordValidator {

    static func isValid(_ password: String) -> Bool {
        return password.count >= 6
    }
}
