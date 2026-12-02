
import Foundation
import LocalAuthentication

class FaceIDService {

    // MARK: - Face ID Authentication

    func authenticate() async throws -> Bool {

        let context = LAContext()

        var error: NSError?

        // Check whether Face ID is available

        guard context.canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        ) else {

            throw error ?? NSError(
                domain: "AuthenticationError",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                    "Face ID is unavailable. Please continue with email login."
                ]
            )
        }

        // Check biometric type

        guard context.biometryType == .faceID else {

            throw NSError(
                domain: "AuthenticationError",
                code: 2,
                userInfo: [
                    NSLocalizedDescriptionKey:
                    "Face ID is not available on this device."
                ]
            )
        }

        // Perform Face ID authentication

        let success = try await context.evaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            localizedReason: "Unlock Plant Care Tracker using Face ID"
        )

        return success
    }
}
