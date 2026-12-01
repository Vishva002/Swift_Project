
import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct EditPlantView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var plant: Plant

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImageData: Data?
    @State private var errorMessage = ""

    // MARK: - Body

    var body: some View {

        NavigationStack {

            Form {

                // MARK: - Plant Photo

                Section("Plant Photo") {

                    VStack(spacing: 12) {

                        if let imageData = selectedImageData,
                           let uiImage = UIImage(data: imageData) {

                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 180)
                                .frame(maxWidth: .infinity)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 15)
                                )

                        } else {

                            Image(systemName: "leaf.fill")
                                .font(.system(size: 55))
                                .foregroundStyle(.green)
                                .frame(height: 150)
                                .frame(maxWidth: .infinity)
                        }

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images
                        ) {

                            Label(
                                "Change Photo",
                                systemImage: "photo"
                            )
                            .foregroundStyle(.green)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                // MARK: - Plant Information

                Section("Plant Information") {

                    TextField(
                        "Plant Name",
                        text: $plant.name
                    )

                    TextField(
                        "Plant Type",
                        text: $plant.plantType
                    )
                }

                // MARK: - Watering Details

                Section("Watering Details") {

                    Stepper(
                        "Water every \(plant.wateringInterval) days",
                        value: $plant.wateringInterval,
                        in: 1...30
                    )

                    DatePicker(
                        "Last Watered",
                        selection: $plant.lastWatered,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                }

                // MARK: - Error Message

                if !errorMessage.isEmpty {

                    Section {

                        Text(errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                // MARK: - Save Changes

                Section {

                    Button("Save Changes") {

                        saveChanges()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(.green)
                }
            }

            .navigationTitle("Edit Plant")
            .navigationBarTitleDisplayMode(.inline)

            // MARK: - Toolbar

            .toolbar {

                ToolbarItem(placement: .topBarLeading) {

                    Button("Cancel") {

                        dismiss()
                    }
                }
            }

            // MARK: - Load Existing Photo

            .onAppear {

                selectedImageData = plant.imageData
            }

            // MARK: - Photo Selection

            .onChange(of: selectedPhoto) { _, newPhoto in

                guard let newPhoto else {
                    return
                }

                Task {

                    await loadPhoto(from: newPhoto)
                }
            }
        }
    }

    // MARK: - Load Photo

    private func loadPhoto(from item: PhotosPickerItem) async {

        do {

            if let data = try await item.loadTransferable(
                type: Data.self
            ) {

                selectedImageData = data
                errorMessage = ""

            } else {

                errorMessage = "Unable to load photo."
            }

        } catch {

            errorMessage = "Unable to load photo."
        }
    }

    // MARK: - Save Changes

    private func saveChanges() {

        let trimmedName = plant.name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let trimmedType = plant.plantType.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        // Validate Plant Name

        guard !trimmedName.isEmpty else {

            errorMessage = "Please enter plant name."
            return
        }

        // Validate Plant Type

        guard !trimmedType.isEmpty else {

            errorMessage = "Please enter plant type."
            return
        }

        // Update Plant Information

        plant.name = trimmedName
        plant.plantType = trimmedType
        plant.imageData = selectedImageData

        do {

            // Save updated plant

            try modelContext.save()

            // Cancel old watering reminder

            NotificationService.shared.cancelReminder(
                for: plant
            )

            // Schedule updated watering reminder

            NotificationService.shared.scheduleReminder(
                for: plant
            )

            // Close Edit Screen

            dismiss()

        } catch {

            errorMessage =
                "Unable to update plant: \(error.localizedDescription)"
        }
    }
}

// MARK: - Preview

#Preview {

    EditPlantView(
        plant: Plant(
            name: "Rose",
            plantType: "Outdoor",
            wateringInterval: 3,
            lastWatered: Date(),
            imageName: "leaf.fill"
        )
    )
    .modelContainer(for: Plant.self)
}
