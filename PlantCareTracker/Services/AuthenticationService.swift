
import Foundation
import FirebaseAuth

class AuthenticationService {

    // MARK: - Sign Up
    func signUp(name: String, email: String, password: String) async throws {

        let result = try await Auth.auth().createUser(
            withEmail: email,
            password: password
        )

        let changeRequest = result.user.createProfileChangeRequest()
        changeRequest.displayName = name

        try await changeRequest.commitChanges()
    }
    // MARK: - Sign In
    func signIn(email: String, password: String) async throws {

        try await Auth.auth().signIn(
            withEmail: email,
            password: password
        )
    }

    // MARK: - Sign Out
    func signOut() throws {
        try Auth.auth().signOut()
    }
}
