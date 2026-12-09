
import Foundation
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {

    private let authService = AuthenticationService()

    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var isAuthenticated = false

    @Published var resetPasswordMessage = ""
    @Published var isPasswordResetSent = false

    // MARK: - Sign Up

    func signUp(
        name: String,
        email: String,
        password: String
    ) async {

        isLoading = true
        errorMessage = ""

        defer {
            isLoading = false
        }

        do {

            try await authService.signUp(
                name: name,
                email: email,
                password: password
            )

            isAuthenticated = true

        } catch {

            errorMessage = error.localizedDescription
            isAuthenticated = false
        }
    }

    // MARK: - Sign In

    func signIn(
        email: String,
        password: String
    ) async {

        isLoading = true
        errorMessage = ""

        defer {
            isLoading = false
        }

        do {

            try await authService.signIn(
                email: email,
                password: password
            )

            isAuthenticated = true

        } catch {

            errorMessage = error.localizedDescription
            isAuthenticated = false
        }
    }

    // MARK: - Forgot Password

    func resetPassword(email: String) async {

        isLoading = true
        errorMessage = ""
        resetPasswordMessage = ""
        isPasswordResetSent = false

        defer {
            isLoading = false
        }

        do {

            try await authService.sendPasswordReset(
                email: email
            )

            isPasswordResetSent = true

            resetPasswordMessage =
                "Password reset link has been sent to your email."

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Sign Out

    func signOut() {

        errorMessage = ""

        do {

            try authService.signOut()

            isAuthenticated = false

        } catch {

            errorMessage = error.localizedDescription
        }
    }
}
