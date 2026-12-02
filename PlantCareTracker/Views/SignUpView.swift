
import SwiftUI

struct SignUpView: View {

    @StateObject private var viewModel = AuthenticationViewModel()

    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var validationMessage = ""

    var onSignUpSuccess: () -> Void = {}

    var body: some View {

        ScrollView {

            VStack(spacing: 22) {

                Spacer(minLength: 25)

                // MARK: - App Logo

                Image(systemName: "leaf.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.green)

                Text("Create Account")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Join us and start caring for your plants")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                // MARK: - Registration Form

                VStack(spacing: 15) {

                    TextField("Full Name", text: $fullName)
                        .textContentType(.name)
                        .textInputAutocapitalization(.words)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    TextField("Email Address", text: $email)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    SecureField("Password", text: $password)
                        .textContentType(.newPassword)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    SecureField("Confirm Password", text: $confirmPassword)
                        .textContentType(.newPassword)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                // MARK: - Validation Message

                if !validationMessage.isEmpty {

                    Text(validationMessage)
                        .foregroundStyle(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }

                // MARK: - Firebase Error

                if !viewModel.errorMessage.isEmpty {

                    Text(viewModel.errorMessage)
                        .foregroundStyle(.red)
                        .font(.caption)
                        .multilineTextAlignment(.center)
                }

                // MARK: - Create Account Button

                Button {

                    Task {

                        validationMessage = ""

                        let trimmedName = fullName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        let trimmedEmail = email.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        if trimmedName.isEmpty {

                            validationMessage = "Please enter your name."

                        } else if trimmedEmail.isEmpty || password.isEmpty || confirmPassword.isEmpty {

                            validationMessage = "Please fill all required fields."

                        } else if !trimmedEmail.contains("@") || !trimmedEmail.contains(".") {

                            validationMessage = "Please enter a valid email address."

                        } else if password != confirmPassword {

                            validationMessage = "Passwords do not match."

                        } else if password.count < 6 {

                            validationMessage = "Password must contain at least 6 characters."

                        } else {

                            await viewModel.signUp(
                                name: trimmedName,
                                email: trimmedEmail,
                                password: password
                            )

                            if viewModel.isAuthenticated {
                                onSignUpSuccess()
                            }
                        }
                    }

                } label: {

                    HStack {

                        if viewModel.isLoading {

                            ProgressView()
                                .tint(.white)

                        } else {

                            Text("Create Account")
                                .fontWeight(.bold)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.green)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .disabled(viewModel.isLoading)

                Spacer(minLength: 25)
            }
            .padding(25)
        }
        .navigationTitle("Sign Up")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SignUpView()
    }
}
