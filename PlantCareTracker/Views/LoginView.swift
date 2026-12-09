
import SwiftUI

struct LoginView: View {

    @StateObject private var viewModel = AuthenticationViewModel()

    @State private var email = ""
    @State private var password = ""

    var onLoginSuccess: () -> Void = {}
    var onSignUpSuccess: () -> Void = {}

    private var isFormValid: Bool {
        !email.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty && !password.isEmpty
    }

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 25) {

                    Spacer(minLength: 30)

                    // MARK: - App Logo

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 65))
                        .foregroundStyle(.green)

                    Text("Plant Care Tracker")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("Welcome Back!")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Login to take care of your plants")
                        .foregroundStyle(.secondary)

                    // MARK: - Login Form

                    VStack(spacing: 18) {

                        TextField("Email Address", text: $email)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )

                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                    }

                    // MARK: - Error Message

                    if !viewModel.errorMessage.isEmpty {

                        Text(viewModel.errorMessage)
                            .foregroundStyle(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                    }

                    // MARK: - Forgot Password

                    HStack {

                        Spacer()

                        NavigationLink {
                            ForgotPasswordView(
                                initialEmail: email
                            )
                        } label: {

                            Text("Forgot Password?")
                                .foregroundStyle(.green)
                        }
                    }

                    // MARK: - Sign In Button

                    Button {

                        Task {

                            await viewModel.signIn(
                                email: email.trimmingCharacters(
                                    in: .whitespacesAndNewlines
                                ),
                                password: password
                            )

                            if viewModel.isAuthenticated {
                                onLoginSuccess()
                            }
                        }

                    } label: {

                        HStack {

                            if viewModel.isLoading {

                                ProgressView()
                                    .tint(.white)

                            } else {

                                Text("Sign In")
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
                    .disabled(!isFormValid || viewModel.isLoading)
                    .opacity(
                        (!isFormValid || viewModel.isLoading) ? 0.6 : 1
                    )

                    // MARK: - Sign Up Navigation

                    HStack {

                        Text("Don't have an account?")
                            .foregroundStyle(.secondary)

                        NavigationLink(
                            destination: SignUpView(
                                onSignUpSuccess: onSignUpSuccess
                            )
                        ) {

                            Text("Sign Up")
                                .fontWeight(.bold)
                                .foregroundStyle(.green)
                        }
                    }

                    Spacer(minLength: 30)
                }
                .padding(25)
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    LoginView()
}
