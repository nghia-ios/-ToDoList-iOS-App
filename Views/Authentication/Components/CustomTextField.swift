
import SwiftUI

struct CustomTextField: View {

    let title: String
    let placeholder: String
    let icon: String

    @Binding var text: String

    var isSecure: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {

            Text(title)
                .font(.subheadline)
                .fontWeight(.semibold)

            HStack(spacing: 12) {

                Image(systemName: icon)
                    .foregroundStyle(.secondary)

                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .padding()
            .background(Color.gray.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2))
            }
        }
    }
}

#Preview {
    CustomTextField(
        title: "Email",
        placeholder: "Enter your email",
        icon: "envelope",
        text: .constant("")
    )
    .padding()
}
