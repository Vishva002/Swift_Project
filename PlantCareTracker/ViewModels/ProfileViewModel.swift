
import Foundation
import FirebaseAuth
import Combine
import UIKit

@MainActor
class ProfileViewModel: ObservableObject {

    // MARK: - User Information

    @Published var userName: String = ""
    @Published var email: String = ""
    @Published var profileImageData: Data? = nil

    // MARK: - Error Message

    @Published var errorMessage: String = ""

    // MARK: - Authentication Service

    private let authService = AuthenticationService()

    // MARK: - Load Profile

    func loadProfile() {

        guard let user = Auth.auth().currentUser else {

            errorMessage = "No authenticated user found."
            return
        }

        userName = user.displayName ?? "Plant Lover"
        email = user.email ?? "No email available"

        // Load saved profile photo

        let photoKey = "profilePhoto_\(user.uid)"

        profileImageData = UserDefaults.standard.data(
            forKey: photoKey
        )

        errorMessage = ""
    }

    // MARK: - Save Profile Photo

    func saveProfilePhoto(_ data: Data) {

        guard let user = Auth.auth().currentUser else {

            errorMessage = "User not authenticated."
            return
        }

        guard let image = UIImage(data: data),
              let compressedData = image.jpegData(
                compressionQuality: 0.7
              ) else {

            errorMessage = "Unable to process selected image."
            return
        }

        let photoKey = "profilePhoto_\(user.uid)"

        UserDefaults.standard.set(
            compressedData,
            forKey: photoKey
        )

        profileImageData = compressedData
        errorMessage = ""
    }

    // MARK: - Remove Profile Photo

    func removeProfilePhoto() {

        guard let user = Auth.auth().currentUser else {
            return
        }

        let photoKey = "profilePhoto_\(user.uid)"

        UserDefaults.standard.removeObject(
            forKey: photoKey
        )

        profileImageData = nil
    }

    // MARK: - Sign Out

    func signOut() -> Bool {

        do {

            try authService.signOut()

            errorMessage = ""
            return true

        } catch {

            errorMessage = "Sign out failed: \(error.localizedDescription)"
            return false
        }
    }
}
