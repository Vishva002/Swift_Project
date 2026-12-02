
import SwiftUI
import FirebaseAuth

struct AuthenticationGateView: View {

    // MARK: - State

    @State private var isChecking = true
    @State private var isUnlocked = false
    @State private var isFirebaseAuthenticated = false
    @State private var showLogin = false
    @State private var errorMessage = ""

    @State private var hasReceivedInitialAuthState = false

    @State private var authListener:
        AuthStateDidChangeListenerHandle?

    private let faceIDService = FaceIDService()

    // MARK: - Body

    var body: some View {

        Group {

            if isChecking {

                VStack(spacing: 15) {

                    ProgressView()

                    Text("Securing your app...")
                        .foregroundStyle(.secondary)
                }

            } else if isFirebaseAuthenticated && isUnlocked {

                DashboardView(
                    onSignOut: {
                        handleSignedOut()
                    }
                )
                .id("dashboard")

            } else if showLogin {

                LoginView(
                    onLoginSuccess: {
                        handleLoginSuccess()
                    },
                    onSignUpSuccess: {
                        handleLoginSuccess()
                    }
                )
                .id("login")

            } else {

                // MARK: - Authentication Required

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

                    // Try Face ID Again

                    Button("Try Again") {
                        Task {
                            await authenticateUser()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                    // Manual Login Fallback

                    Button("Continue with Email Login") {

                        showLogin = true
                        errorMessage = ""
                    }
                    .foregroundStyle(.green)
                }
                .padding()
            }
        }

        // MARK: - Firebase Authentication Listener

        .onAppear {
            addAuthenticationListener()
        }

        // MARK: - Remove Listener

        .onDisappear {
            removeAuthenticationListener()
        }
    }

    // MARK: - Add Firebase Listener

    private func addAuthenticationListener() {

        guard authListener == nil else {
            return
        }

        authListener = Auth.auth().addStateDidChangeListener {
            _, user in

            Task { @MainActor in

                // Initial Firebase authentication check

                if !hasReceivedInitialAuthState {

                    hasReceivedInitialAuthState = true

                    if user != nil {

                        isFirebaseAuthenticated = true

                        // Existing session requires Face ID.

                        await authenticateUser()

                    } else {

                        isFirebaseAuthenticated = false
                        isUnlocked = false
                        showLogin = true
                        isChecking = false
                    }

                    return
                }

                // Firebase sign-out event

                if user == nil {

                    handleSignedOut()

                } else {

                    isFirebaseAuthenticated = true
                }
            }
        }
    }

    // MARK: - Remove Firebase Listener

    private func removeAuthenticationListener() {

        if let listener = authListener {

            Auth.auth().removeStateDidChangeListener(listener)

            authListener = nil
        }
    }

    // MARK: - Handle Login Success

    private func handleLoginSuccess() {

        guard Auth.auth().currentUser != nil else {

            errorMessage =
                "Unable to verify your account. Please try again."

            return
        }

        isFirebaseAuthenticated = true
        isUnlocked = true
        showLogin = false
        isChecking = false
        errorMessage = ""
    }

    // MARK: - Face ID Authentication

    @MainActor
    private func authenticateUser() async {

        isChecking = true
        errorMessage = ""

        do {

            let success = try await faceIDService.authenticate()

            isUnlocked = success

            if success {

                errorMessage = ""

            } else {

                errorMessage =
                    "Authentication failed. Please try again."
            }

        } catch {

            isUnlocked = false

            errorMessage = error.localizedDescription
        }

        isChecking = false
    }

    // MARK: - Handle Sign Out

    // Firebase sign-out is already handled by ProfileViewModel.
    // This function only updates the authentication UI.

    private func handleSignedOut() {

        isFirebaseAuthenticated = false
        isUnlocked = false
        showLogin = true
        isChecking = false
        errorMessage = ""
    }
}

// MARK: - Preview

#Preview {
    AuthenticationGateView()
}
