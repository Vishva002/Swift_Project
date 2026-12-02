
import SwiftUI
import SwiftData
import UIKit

struct PlantDetailView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let plant: Plant

    @StateObject private var viewModel: PlantDetailViewModel

    @State private var showEditSheet = false
    @State private var showDeleteAlert = false

    // MARK: - Initializer

    init(plant: Plant) {
        self.plant = plant

        _viewModel = StateObject(
            wrappedValue: PlantDetailViewModel()
        )
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 22) {

                // MARK: - Plant Photo

                Group {

                    if let imageData = plant.imageData,
                       let uiImage = UIImage(data: imageData) {

                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()

                    } else {

                        ZStack {
                            Color.green.opacity(0.1)

                            Image(systemName: "leaf.fill")
                                .font(.system(size: 70))
                                .foregroundStyle(.green)
                        }
                    }
                }
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .clipShape(
                    RoundedRectangle(cornerRadius: 20)
                )

                // MARK: - Plant Name

                VStack(alignment: .leading, spacing: 8) {

                    Text(plant.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Label(
                        plant.plantType,
                        systemImage: "leaf"
                    )
                    .foregroundStyle(.secondary)
                }

                // MARK: - Plant Information

                VStack(alignment: .leading, spacing: 15) {

                    Text("Plant Information")
                        .font(.title3)
                        .fontWeight(.bold)

                    // Location

                    HStack {
                        Label(
                            "Location",
                            systemImage: "location.fill"
                        )

                        Spacer()

                        Text(plant.location)
                            .fontWeight(.semibold)
                    }

                    Divider()

                    // Sunlight Requirement

                    HStack {
                        Label(
                            "Sunlight",
                            systemImage: "sun.max.fill"
                        )

                        Spacer()

                        Text(plant.sunlightNeed)
                            .fontWeight(.semibold)
                    }

                    Divider()

                    // Care Notes

                    VStack(alignment: .leading, spacing: 8) {

                        Label(
                            "Care Notes",
                            systemImage: "note.text"
                        )
                        .fontWeight(.medium)

                        Text(
                            plant.careNotes.isEmpty
                            ? "No care notes added."
                            : plant.careNotes
                        )
                        .foregroundStyle(.secondary)
                        .frame(
                            maxWidth: .infinity,
                            alignment: .leading
                        )
                    }
                }
                .padding()
                .background(
                    Color(.secondarySystemGroupedBackground)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - Watering Information

                VStack(alignment: .leading, spacing: 15) {

                    Text("Watering Information")
                        .font(.title3)
                        .fontWeight(.bold)

                    // Watering Interval

                    HStack {

                        Label(
                            "Watering Interval",
                            systemImage: "drop.fill"
                        )

                        Spacer()

                        Text(
                            "Every \(plant.wateringInterval) days"
                        )
                        .fontWeight(.semibold)
                    }

                    Divider()

                    // Last Watered

                    HStack {

                        Label(
                            "Last Watered",
                            systemImage: "calendar"
                        )

                        Spacer()

                        Text(
                            plant.lastWatered,
                            style: .date
                        )
                        .fontWeight(.semibold)
                    }

                    Divider()

                    // Next Watering

                    HStack {

                        Label(
                            "Next Watering",
                            systemImage: "clock"
                        )

                        Spacer()

                        Text(
                            viewModel.nextWateringDate(for: plant),
                            style: .date
                        )
                        .fontWeight(.semibold)
                    }

                    Divider()

                    // Current Status

                    HStack {

                        Text("Current Status")

                        Spacer()

                        Label(
                            viewModel.wateringStatus(for: plant),
                            systemImage: statusIcon
                        )
                        .foregroundStyle(statusColor)
                    }
                }
                .padding()
                .background(
                    Color(.secondarySystemGroupedBackground)
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 18)
                )

                // MARK: - Watering Button

                Button {

                    viewModel.markAsWatered(
                        plant: plant,
                        modelContext: modelContext
                    )

                } label: {

                    Label(
                        "Mark as Watered",
                        systemImage: "drop.fill"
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

                // MARK: - Delete Button

                Button(role: .destructive) {

                    showDeleteAlert = true

                } label: {

                    Label(
                        "Delete Plant",
                        systemImage: "trash"
                    )
                    .font(.headline)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.08))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 14)
                    )
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Plant Details")
        .navigationBarTitleDisplayMode(.inline)

        // MARK: - Edit Toolbar

        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button {
                    showEditSheet = true

                } label: {

                    Image(systemName: "pencil")
                        .foregroundStyle(.green)
                }
            }
        }

        // MARK: - Edit Sheet

        .sheet(isPresented: $showEditSheet) {
            EditPlantView(plant: plant)
        }

        // MARK: - Watering Alert

        .alert(
            "Plant Watered Successfully!",
            isPresented: $viewModel.showWateredMessage
        ) {

            Button("OK", role: .cancel) { }

        } message: {

            Text("\(plant.name) watering status updated.")
        }

        // MARK: - Delete Confirmation

        .alert(
            "Delete Plant?",
            isPresented: $showDeleteAlert
        ) {

            Button("Cancel", role: .cancel) { }

            Button("Delete", role: .destructive) {

                let deleted = viewModel.deletePlant(
                    plant: plant,
                    modelContext: modelContext
                )

                if deleted {
                    dismiss()
                }
            }

        } message: {

            Text(
                "Are you sure you want to delete \(plant.name)? This action cannot be undone."
            )
        }

        // MARK: - Error Alert

        .alert(
            "Error",
            isPresented: Binding(
                get: {
                    !viewModel.errorMessage.isEmpty
                },
                set: {
                    if !$0 {
                        viewModel.errorMessage = ""
                    }
                }
            )
        ) {

            Button("OK", role: .cancel) {
                viewModel.errorMessage = ""
            }

        } message: {

            Text(viewModel.errorMessage)
        }
    }

    // MARK: - Status Icon

    private var statusIcon: String {

        switch viewModel.wateringStatus(for: plant) {

        case "Needs Water Today":
            return "drop.fill"

        case "Water Soon":
            return "clock.fill"

        default:
            return "checkmark.circle.fill"
        }
    }

    // MARK: - Status Color

    private var statusColor: Color {

        switch viewModel.wateringStatus(for: plant) {

        case "Needs Water Today":
            return .red

        case "Water Soon":
            return .orange

        default:
            return .green
        }
    }
}

// MARK: - Preview

#Preview {

    PlantDetailView(
        plant: Plant(
            name: "Rose",
            plantType: "Outdoor",
            wateringInterval: 3,
            lastWatered: Date(),
            imageName: "leaf.fill",
            location: "Garden",
            sunlightNeed: "Full Sun",
            careNotes: "Water regularly and provide enough sunlight."
        )
    )
    .modelContainer(for: Plant.self)
}
