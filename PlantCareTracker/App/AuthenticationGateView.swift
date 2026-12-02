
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
                        isFirebaseAuthenticated = false
                        isUnlocked = false
                        showLogin = true
                        isChecking = false
                    }
                )
                .id("dashboard")

            } else if showLogin {

                LoginView(
                    onLoginSuccess: {
                        isFirebaseAuthenticated =
                            Auth.auth().currentUser != nil

                        isUnlocked = true
                        showLogin = false
                    },
                    onSignUpSuccess: {
                        isFirebaseAuthenticated =
                            Auth.auth().currentUser != nil

                        isUnlocked = true
                        showLogin = false
                    }
                )
                .id("login")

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

        // MARK: - Firebase Authentication Listener

        .onAppear {

            guard authListener == nil else {
                return
            }

            authListener =
                Auth.auth().addStateDidChangeListener { _, user in

                    Task { @MainActor in

                        if !hasReceivedInitialAuthState {

                            hasReceivedInitialAuthState = true

                            if user != nil {

                                isFirebaseAuthenticated = true
                                await authenticateUser()

                            } else {

                                isFirebaseAuthenticated = false
                                isUnlocked = false
                                showLogin = true
                                isChecking = false
                            }

                            return
                        }

                        if user != nil {

                            isFirebaseAuthenticated = true
                            isUnlocked = true
                            showLogin = false
                            errorMessage = ""
                            isChecking = false

                        } else {

                            isFirebaseAuthenticated = false
                            isUnlocked = false
                            showLogin = true
                            isChecking = false
                            errorMessage = ""
                        }
                    }
                }
        }

        // MARK: - Remove Listener

        .onDisappear {

            if let listener = authListener {

                Auth.auth().removeStateDidChangeListener(listener)
                authListener = nil
            }
        }
    }

    // MARK: - Face ID Authentication

    private func authenticateUser() async {

        isChecking = true
        errorMessage = ""

        do {

            let success = try await faceIDService.authenticate()

            isUnlocked = success

            if !success {
                errorMessage = "Authentication failed. Please try again."
            }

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
