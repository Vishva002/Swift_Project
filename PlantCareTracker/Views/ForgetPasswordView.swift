
import SwiftUI

struct ForgotPasswordView: View {

    // MARK: - ViewModel

    @StateObject private var viewModel = AuthenticationViewModel()

    // MARK: - Properties

    @State private var email = ""

    var initialEmail: String = ""

    // MARK: - Email Validation

    private var isEmailValid: Bool {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        return trimmedEmail.contains("@") &&
               trimmedEmail.contains(".")
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(spacing: 25) {

                Spacer(minLength: 50)

                // MARK: - Icon

                Image(systemName: "lock.rotation")
                    .font(.system(size: 65))
                    .foregroundStyle(.green)

                // MARK: - Heading

                Text("Forgot Password?")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text(
                    "Don't worry! Enter your registered email address. We'll send you a link to reset your password."
                )
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

                // MARK: - Email Field

                VStack(alignment: .leading, spacing: 10) {

                    Text("Email Address")
                        .font(.headline)

                    TextField(
                        "Enter your email",
                        text: $email
                    )
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                    .disabled(viewModel.isPasswordResetSent)
                }

                // MARK: - Success Message

                if viewModel.isPasswordResetSent {

                    VStack(spacing: 12) {

                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 35))
                            .foregroundStyle(.green)

                        Text(viewModel.resetPasswordMessage)
                            .foregroundStyle(.green)
                            .multilineTextAlignment(.center)

                        Text(
                            "Please check your inbox and spam folder."
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.green.opacity(0.1))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }

                // MARK: - Error Message

                if !viewModel.errorMessage.isEmpty {

                    Text(viewModel.errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                // MARK: - Send Reset Link Button

                Button {

                    Task {

                        await viewModel.resetPassword(
                            email: email.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            )
                        )
                    }

                } label: {

                    HStack {

                        if viewModel.isLoading {

                            ProgressView()
                                .tint(.white)

                        } else {

                            Text("Send Reset Link")
                                .fontWeight(.bold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .foregroundStyle(.white)
                    .background(.green)
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                }
                .disabled(
                    !isEmailValid ||
                    viewModel.isLoading ||
                    viewModel.isPasswordResetSent
                )
                .opacity(
                    (!isEmailValid ||
                     viewModel.isLoading ||
                     viewModel.isPasswordResetSent) ? 0.6 : 1
                )

                Spacer(minLength: 30)
            }
            .padding(25)
        }
        .navigationTitle("Reset Password")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if email.isEmpty {
                email = initialEmail
            }
        }
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
}
