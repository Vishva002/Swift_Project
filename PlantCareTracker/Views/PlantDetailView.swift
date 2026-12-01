
import SwiftUI
import SwiftData
import UIKit

struct PlantDetailView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var plant: Plant

    @State private var showWateredMessage = false
    @State private var showEditSheet = false
    @State private var showDeleteAlert = false
    @State private var errorMessage = ""

    // MARK: - Next Watering Date

    private var nextWateringDate: Date {

        Calendar.current.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) ?? plant.lastWatered
    }

    // MARK: - Watering Status

    private var needsWater: Bool {

        Calendar.current.startOfDay(for: nextWateringDate) <=
        Calendar.current.startOfDay(for: Date())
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
                .clipShape(RoundedRectangle(cornerRadius: 20))

                // MARK: - Plant Name

                VStack(alignment: .leading, spacing: 8) {

                    Text(plant.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Label(plant.plantType, systemImage: "leaf")
                        .foregroundStyle(.secondary)
                }

                // MARK: - Watering Information

                VStack(alignment: .leading, spacing: 15) {

                    Text("Watering Information")
                        .font(.title3)
                        .fontWeight(.bold)

                    HStack {

                        Label(
                            "Watering Interval",
                            systemImage: "drop.fill"
                        )

                        Spacer()

                        Text("Every \(plant.wateringInterval) days")
                            .fontWeight(.semibold)
                    }

                    Divider()

                    HStack {

                        Label(
                            "Last Watered",
                            systemImage: "calendar"
                        )

                        Spacer()

                        Text(plant.lastWatered, style: .date)
                            .fontWeight(.semibold)
                    }

                    Divider()

                    HStack {

                        Label(
                            "Next Watering",
                            systemImage: "clock"
                        )

                        Spacer()

                        Text(nextWateringDate, style: .date)
                            .fontWeight(.semibold)
                    }

                    Divider()

                    HStack {

                        Text("Current Status")

                        Spacer()

                        Label(
                            needsWater ? "Needs Water" : "Healthy",
                            systemImage: needsWater
                                ? "drop.fill"
                                : "checkmark.circle.fill"
                        )
                        .foregroundStyle(
                            needsWater ? .blue : .green
                        )
                    }
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 18))

                // MARK: - Watering Button

                Button {

                    markAsWatered()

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
                    .clipShape(RoundedRectangle(cornerRadius: 14))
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
                    .clipShape(RoundedRectangle(cornerRadius: 14))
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
            isPresented: $showWateredMessage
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

                deletePlant()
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
                get: { !errorMessage.isEmpty },
                set: { if !$0 { errorMessage = "" } }
            )
        ) {

            Button("OK", role: .cancel) {

                errorMessage = ""
            }

        } message: {

            Text(errorMessage)
        }
    }

    // MARK: - Mark as Watered

    private func markAsWatered() {

        plant.lastWatered = Date()

        do {

            try modelContext.save()

            // Cancel previous reminder
            NotificationService.shared.cancelReminder(for: plant)

            // Schedule the next reminder
            NotificationService.shared.scheduleReminder(for: plant)

            showWateredMessage = true

        } catch {

            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Delete Plant

    private func deletePlant() {

        // Cancel scheduled reminder
        NotificationService.shared.cancelReminder(for: plant)

        // Delete plant
        modelContext.delete(plant)

        do {

            try modelContext.save()

            dismiss()

        } catch {

            errorMessage =
                "Unable to delete plant: \(error.localizedDescription)"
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
            imageName: "leaf.fill"
        )
    )
    .modelContainer(for: Plant.self)
}
