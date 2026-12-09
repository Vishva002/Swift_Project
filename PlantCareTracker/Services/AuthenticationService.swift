
import Foundation
import FirebaseAuth

class AuthenticationService {

    // MARK: - Sign Up

    func signUp(
        name: String,
        email: String,
        password: String
    ) async throws {

        let trimmedName = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedName.isEmpty else {
            throw AuthenticationError.emptyName
        }

        guard !trimmedEmail.isEmpty else {
            throw AuthenticationError.emptyEmail
        }

        guard !password.isEmpty else {
            throw AuthenticationError.emptyPassword
        }

        // Create Firebase account

        let result = try await Auth.auth().createUser(
            withEmail: trimmedEmail,
            password: password
        )

        // Update user's display name

        let changeRequest = result.user.createProfileChangeRequest()
        changeRequest.displayName = trimmedName

        try await changeRequest.commitChanges()
    }

    // MARK: - Sign In

    func signIn(
        email: String,
        password: String
    ) async throws {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedEmail.isEmpty else {
            throw AuthenticationError.emptyEmail
        }

        guard !password.isEmpty else {
            throw AuthenticationError.emptyPassword
        }

        try await Auth.auth().signIn(
            withEmail: trimmedEmail,
            password: password
        )
    }

    // MARK: - Forgot Password

    func sendPasswordReset(email: String) async throws {

        let trimmedEmail = email.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmedEmail.isEmpty else {
            throw AuthenticationError.emptyEmail
        }

        try await Auth.auth().sendPasswordReset(
            withEmail: trimmedEmail
        )
    }

    // MARK: - Sign Out

    func signOut() throws {
        try Auth.auth().signOut()
    }

    // MARK: - Current User

    var currentUser: User? {
        return Auth.auth().currentUser
    }

    // MARK: - Authentication Status

    var isAuthenticated: Bool {
        return Auth.auth().currentUser != nil
    }
}

// MARK: - Authentication Errors

enum AuthenticationError: LocalizedError {

    case emptyName
    case emptyEmail
    case emptyPassword

    var errorDescription: String? {

        switch self {

        case .emptyName:
            return "Please enter your name."

        case .emptyEmail:
            return "Please enter your email address."

        case .emptyPassword:
            return "Please enter your password."
        }
    }
}
