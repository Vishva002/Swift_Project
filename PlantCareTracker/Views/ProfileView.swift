
import SwiftUI
import PhotosUI

struct ProfileView: View {

    // MARK: - Sign Out Callback

    var onSignOut: () -> Void = {}

    // MARK: - ViewModel

    @StateObject private var viewModel = ProfileViewModel()

    @Environment(\.dismiss) private var dismiss

    // MARK: - State

    @State private var selectedPhoto: PhotosPickerItem? = nil
    @State private var showSignOutAlert = false
    @State private var showRemovePhotoAlert = false

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 25) {

                    // MARK: - Profile Photo

                    VStack(spacing: 12) {

                        if let imageData = viewModel.profileImageData,
                           let uiImage = UIImage(data: imageData) {

                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 125, height: 125)
                                .clipShape(Circle())

                        } else {

                            Image(systemName: "person.crop.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 125, height: 125)
                                .foregroundStyle(.green)
                        }

                        // Choose Photo

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {

                            Label(
                                viewModel.profileImageData == nil
                                    ? "Choose Profile Photo"
                                    : "Change Photo",
                                systemImage: "camera"
                            )
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.green)
                        }

                        // Remove Photo

                        if viewModel.profileImageData != nil {

                            Button(role: .destructive) {
                                showRemovePhotoAlert = true
                            } label: {

                                Text("Remove Photo")
                                    .font(.caption)
                            }
                        }
                    }

                    // MARK: - User Information

                    VStack(spacing: 6) {

                        Text(viewModel.userName)
                            .font(.title2)
                            .fontWeight(.bold)

                        Text(viewModel.email)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // MARK: - Account Information

                    VStack(alignment: .leading, spacing: 15) {

                        Text("Account Information")
                            .font(.headline)

                        HStack {

                            Label("Name", systemImage: "person")

                            Spacer()

                            Text(viewModel.userName)
                                .foregroundStyle(.secondary)
                        }

                        Divider()

                        HStack {

                            Label("Email", systemImage: "envelope")

                            Spacer()

                            Text(viewModel.email)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }

                        Divider()

                        HStack {

                            Label(
                                "Account",
                                systemImage: "checkmark.shield"
                            )

                            Spacer()

                            Text("Firebase")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 15)
                    )

                    // MARK: - Error Message

                    if !viewModel.errorMessage.isEmpty {

                        Text(viewModel.errorMessage)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }

                    // MARK: - Sign Out Button

                    Button {

                        showSignOutAlert = true

                    } label: {

                        Label(
                            "Sign Out",
                            systemImage: "rectangle.portrait.and.arrow.right"
                        )
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.red)
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("My Profile")
            .navigationBarTitleDisplayMode(.inline)

            // MARK: - Toolbar

            .toolbar {

                ToolbarItem(placement: .topBarTrailing) {

                    Button("Done") {
                        dismiss()
                    }
                }
            }

            // MARK: - Load Profile

            .onAppear {
                viewModel.loadProfile()
            }

            // MARK: - Photo Selection

            .onChange(of: selectedPhoto) { newPhoto in

                Task {

                    guard let newPhoto = newPhoto else {
                        return
                    }

                    do {

                        if let imageData = try await newPhoto.loadTransferable(
                            type: Data.self
                        ) {

                            viewModel.saveProfilePhoto(imageData)
                        }

                    } catch {

                        viewModel.errorMessage =
                            "Unable to load selected photo."
                    }
                }
            }

            // MARK: - Remove Photo Alert

            .alert(
                "Remove Profile Photo?",
                isPresented: $showRemovePhotoAlert
            ) {

                Button("Cancel", role: .cancel) { }

                Button("Remove", role: .destructive) {

                    viewModel.removeProfilePhoto()
                }

            } message: {

                Text("Your saved profile photo will be removed.")
            }

            // MARK: - Sign Out Alert

            .alert(
                "Sign Out",
                isPresented: $showSignOutAlert
            ) {

                Button("Cancel", role: .cancel) { }

                Button("Sign Out", role: .destructive) {

                    if viewModel.signOut() {
                        dismiss()
                        onSignOut()
                    }
                }

            } message: {

                Text("Are you sure you want to sign out?")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ProfileView()
}
