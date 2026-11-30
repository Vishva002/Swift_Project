
import Foundation
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {

    private let authService = AuthenticationService()

    @Published var isLoading = false
    @Published var errorMessage = ""
    @Published var isAuthenticated = false

    // MARK: - Sign Up
    func signUp(name: String, email: String, password: String) async {

        isLoading = true
        errorMessage = ""

        do {
            try await authService.signUp(
                name: name,
                email: email,
                password: password
            )

            isAuthenticated = true

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Sign In
    func signIn(email: String, password: String) async {

        isLoading = true
        errorMessage = ""

        do {
            try await authService.signIn(
                email: email,
                password: password
            )

            isAuthenticated = true

        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Sign Out
    func signOut() {

        do {
            try authService.signOut()
            isAuthenticated = false

        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
