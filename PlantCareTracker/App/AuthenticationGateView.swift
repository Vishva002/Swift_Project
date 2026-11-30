
import SwiftUI
import FirebaseAuth

struct AuthenticationGateView: View {

    @State private var isChecking = true
    @State private var isUnlocked = false
    @State private var showLogin = false
    @State private var errorMessage = ""

    private let faceIDService = FaceIDService()

    var body: some View {

        Group {

            if isChecking {

                VStack(spacing: 15) {

                    ProgressView()

                    Text("Securing your app...")
                        .foregroundStyle(.secondary)
                }

            } else if isUnlocked && Auth.auth().currentUser != nil {

                DashboardView()

            } else if isUnlocked || showLogin {

                loginView

            } else {

                VStack(spacing: 20) {

                    Image(systemName: "faceid")
                        .font(.system(size: 70))
                        .foregroundStyle(.green)

                    Text("Authentication Required")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text(errorMessage)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    Button("Try Again") {

                        Task {
                            await authenticateUser()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    Button("Continue with Email Login") {
                        showLogin = true
                    }
                    .foregroundStyle(.green)
                }
                .padding()
            }
        }
        .task {
            await authenticateUser()
        }
    }

    private var loginView: some View {

        LoginView(
            onLoginSuccess: {
                isUnlocked = true
            },
            onSignUpSuccess: {
                isUnlocked = true
            }
        )
    }

    private func authenticateUser() async {

        isChecking = true
        errorMessage = ""

        do {

            let success = try await faceIDService.authenticate()

            isUnlocked = success

        } catch {

            errorMessage = error.localizedDescription
            isUnlocked = false
        }

        isChecking = false
    }
}

#Preview {
    AuthenticationGateView()
}
