
import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct AddPlantView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel = AddPlantViewModel()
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

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 22) {

                    // MARK: - Plant Photo

                    VStack(spacing: 12) {

                        if let imageData = viewModel.selectedImageData,
                           let uiImage = UIImage(data: imageData) {

                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 190)
                                .frame(maxWidth: .infinity)
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 18)
                                )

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
                            matching: .images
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

                        Label(
                            "Plant Information",
                            systemImage: "leaf.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.green)

                        TextField(
                            "Plant Name",
                            text: $viewModel.plantName
                        )
                        .padding()
                        .background(
                            Color(.secondarySystemGroupedBackground)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )

                        TextField(
                            "Plant Type (Indoor / Outdoor)",
                            text: $viewModel.plantType
                        )
                        .padding()
                        .background(
                            Color(.secondarySystemGroupedBackground)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                    // MARK: - Plant Location

                    VStack(alignment: .leading, spacing: 15) {

                        Label(
                            "Plant Location",
                            systemImage: "location.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.green)

                        Picker(
                            "Select Location",
                            selection: $viewModel.location
                        ) {

                            ForEach(locations, id: \.self) { location in

                                Text(location)
                                    .tag(location)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                    // MARK: - Sunlight Requirement

                    VStack(alignment: .leading, spacing: 15) {

                        Label(
                            "Sunlight Requirement",
                            systemImage: "sun.max.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.orange)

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
                        .pickerStyle(.segmented)

                        Text(sunlightDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                    // MARK: - Care Notes

                    VStack(alignment: .leading, spacing: 15) {

                        Label(
                            "Care Notes",
                            systemImage: "note.text"
                        )
                        .font(.headline)
                        .foregroundStyle(.green)

                        ZStack(alignment: .topLeading) {

                            if viewModel.careNotes.isEmpty {

                                Text("Add plant care instructions...")
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 16)
                            }

                            TextEditor(
                                text: $viewModel.careNotes
                            )
                            .frame(height: 110)
                            .scrollContentBackground(.hidden)
                            .padding(6)
                        }
                        .background(
                            Color(.secondarySystemGroupedBackground)
                        )
                        .clipShape(
                            RoundedRectangle(cornerRadius: 12)
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                    // MARK: - Watering Details

                    VStack(alignment: .leading, spacing: 18) {

                        Label(
                            "Watering Schedule",
                            systemImage: "drop.fill"
                        )
                        .font(.headline)
                        .foregroundStyle(.blue)

                        Stepper(
                            "Water every \(viewModel.wateringInterval) days",
                            value: $viewModel.wateringInterval,
                            in: 1...30
                        )

                        Divider()

                        DatePicker(
                            "Last Watered",
                            selection: $viewModel.lastWatered,
                            in: ...Date(),
                            displayedComponents: .date
                        )
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 18)
                    )

                    // MARK: - Error Message

                    if !viewModel.errorMessage.isEmpty {

                        Text(viewModel.errorMessage)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }

                    // MARK: - Save Button

                    Button {

                        let saved = viewModel.savePlant(
                            modelContext: modelContext
                        )

                        if saved {
                            dismiss()
                        }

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
                        .clipShape(
                            RoundedRectangle(cornerRadius: 14)
                        )
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Add New Plant")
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
                                "Unable to load selected photo."
                        }

                    } catch {

                        viewModel.errorMessage =
                            error.localizedDescription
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
    AddPlantView()
        .modelContainer(for: Plant.self)
}
