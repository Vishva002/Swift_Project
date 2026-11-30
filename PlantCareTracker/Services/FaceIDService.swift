
import Foundation
import LocalAuthentication

class FaceIDService {

    func authenticate() async throws -> Bool {

        let context = LAContext()

        var error: NSError?

        guard context.canEvaluatePolicy(
            .deviceOwnerAuthentication,
            error: &error
        ) else {

            throw error ?? NSError(
                domain: "AuthenticationError",
                code: 1,
                userInfo: [
                    NSLocalizedDescriptionKey:
                    "Face ID and device passcode are unavailable."
                ]
            )
        }

        return try await context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: "Unlock Plant Care Tracker"
        )
    }
}
