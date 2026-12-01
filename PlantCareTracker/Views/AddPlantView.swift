
import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct AddPlantView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var plantName = ""
    @State private var plantType = ""
    @State private var wateringInterval = 3
    @State private var lastWatered = Date()

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var selectedImageData: Data?

    @State private var errorMessage = ""

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 22) {

                    // MARK: - Plant Photo

                    VStack(spacing: 12) {

                        if let imageData = selectedImageData,
                           let uiImage = UIImage(data: imageData) {

                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 190)
                                .frame(maxWidth: .infinity)
                                .clipShape(RoundedRectangle(cornerRadius: 18))

                        } else {

                            ZStack {

                                RoundedRectangle(cornerRadius: 18)
                                    .fill(Color.green.opacity(0.10))
                                    .frame(height: 190)

                                VStack(spacing: 12) {

                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 40))
                                        .foregroundStyle(.green)

                                    Text("Add Your Plant Photo")
                                        .font(.headline)

                                    Text("Choose a photo from your gallery")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }

                        PhotosPicker(
                            selection: $selectedPhoto,
                            matching: .images,
                            photoLibrary: .shared()
                        ) {

                            Label(
                                "Choose Plant Photo",
                                systemImage: "photo.on.rectangle"
                            )
                            .fontWeight(.semibold)
                            .foregroundStyle(.green)
                        }
                    }

                    // MARK: - Plant Information

                    VStack(alignment: .leading, spacing: 15) {

                        Label("Plant Information", systemImage: "leaf.fill")
                            .font(.headline)
                            .foregroundStyle(.green)

                        TextField("Plant Name", text: $plantName)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        TextField("Plant Type (Indoor / Outdoor)", text: $plantType)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // MARK: - Watering Details

                    VStack(alignment: .leading, spacing: 18) {

                        Label("Watering Schedule", systemImage: "drop.fill")
                            .font(.headline)
                            .foregroundStyle(.blue)

                        Stepper(
                            "Water every \(wateringInterval) days",
                            value: $wateringInterval,
                            in: 1...30
                        )

                        Divider()

                        DatePicker(
                            "Last Watered",
                            selection: $lastWatered,
                            in: ...Date(),
                            displayedComponents: .date
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    // MARK: - Error Message

                    if !errorMessage.isEmpty {

                        Text(errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    // MARK: - Save Button

                    Button {

                        savePlant()

                    } label: {

                        Label(
                            "Save Plant",
                            systemImage: "checkmark.circle.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add New Plant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {

                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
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

    // MARK: - Load Selected Photo

    private func loadPhoto(from item: PhotosPickerItem) async {

        do {

            if let imageData = try await item.loadTransferable(type: Data.self) {

                selectedImageData = imageData
                errorMessage = ""

            } else {

                errorMessage = "Unable to load selected photo."
            }

        } catch {

            errorMessage = "Photo loading failed: \(error.localizedDescription)"
        }
    }

    // MARK: - Save Plant

    private func savePlant() {

        let newPlant = Plant(
            name: plantName,
            plantType: plantType,
            wateringInterval: wateringInterval,
            lastWatered: lastWatered,
            imageName: "",
            imageData: selectedImageData
        )

        modelContext.insert(newPlant)

        do {

            try modelContext.save()

            dismiss()

            Task {

                let permissionGranted =
                    await NotificationService.shared.requestPermission()

                if permissionGranted {
                    NotificationService.shared.scheduleReminder(
                        for: newPlant
                    )
                }
            }

        } catch {

            print("Plant saving failed: \(error)")
        }
    }
}

#Preview {
    AddPlantView()
        .modelContainer(for: Plant.self)
}
