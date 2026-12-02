
import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct EditPlantView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let plant: Plant

    @StateObject private var viewModel: EditPlantViewModel
    @State private var selectedPhoto: PhotosPickerItem? = nil

    // MARK: - Options

    private let locations = [
        "Balcony",
        "Living Room",
        "Garden",
        "Office"
    ]

    private let sunlightOptions = [
        "Low",
        "Moderate",
        "High"
    ]

    // MARK: - Initializer

    init(plant: Plant) {

        self.plant = plant

        _viewModel = StateObject(
            wrappedValue: EditPlantViewModel(plant: plant)
        )
    }

    // MARK: - Body

    var body: some View {

        NavigationStack {

            Form {

                // MARK: - Plant Photo

                Section("Plant Photo") {

                    VStack(spacing: 12) {

                        if let imageData = viewModel.selectedImageData,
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
                        text: $viewModel.plantName
                    )

                    TextField(
                        "Plant Type",
                        text: $viewModel.plantType
                    )
                }

                // MARK: - Plant Location

                Section("Plant Location") {

                    Picker(
                        "Select Location",
                        selection: $viewModel.location
                    ) {

                        ForEach(locations, id: \.self) { location in

                            Text(location)
                                .tag(location)
                        }
                    }
                }

                // MARK: - Sunlight Requirement

                Section("Sunlight Requirement") {

                    Picker(
                        "Sunlight",
                        selection: $viewModel.sunlightNeed
                    ) {

                        ForEach(
                            sunlightOptions,
                            id: \.self
                        ) { sunlight in

                            Text(sunlight)
                                .tag(sunlight)
                        }
                    }

                    Text(sunlightDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // MARK: - Care Notes

                Section("Care Notes") {

                    TextEditor(
                        text: $viewModel.careNotes
                    )
                    .frame(minHeight: 100)
                }

                // MARK: - Watering Details

                Section("Watering Details") {

                    Stepper(
                        "Water every \(viewModel.wateringInterval) days",
                        value: $viewModel.wateringInterval,
                        in: 1...30
                    )

                    DatePicker(
                        "Last Watered",
                        selection: $viewModel.lastWatered,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                }

                // MARK: - Error Message

                if !viewModel.errorMessage.isEmpty {

                    Section {

                        Text(viewModel.errorMessage)
                            .foregroundStyle(.red)
                    }
                }

                // MARK: - Save Changes

                Section {

                    Button {

                        let saved = viewModel.saveChanges(
                            plant: plant,
                            modelContext: modelContext
                        )

                        if saved {
                            dismiss()
                        }

                    } label: {

                        HStack {

                            Spacer()

                            Label(
                                "Save Changes",
                                systemImage: "checkmark.circle.fill"
                            )
                            .fontWeight(.bold)
                            .foregroundStyle(.green)

                            Spacer()
                        }
                    }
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

            // MARK: - Photo Selection

            .onChange(of: selectedPhoto) { newPhoto in

                guard let newPhoto = newPhoto else {
                    return
                }

                Task {

                    do {

                        if let imageData = try await newPhoto.loadTransferable(
                            type: Data.self
                        ) {

                            viewModel.setImageData(imageData)

                        } else {

                            viewModel.errorMessage =
                                "Unable to load photo."
                        }

                    } catch {

                        viewModel.errorMessage =
                            "Unable to load photo: \(error.localizedDescription)"
                    }
                }
            }
        }
    }

    // MARK: - Sunlight Description

    private var sunlightDescription: String {

        switch viewModel.sunlightNeed {

        case "Low":
            return "Suitable for plants that need very little sunlight."

        case "High":
            return "Suitable for plants that need plenty of sunlight."

        default:
            return "Suitable for plants that need moderate sunlight."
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
