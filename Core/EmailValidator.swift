
import Foundation

struct EmailValidator {

    static func isValid(_ email: String) -> Bool {

        let email = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

        return email.range(
            of: pattern,
            options: .regularExpression
        ) != nil
    }
}
