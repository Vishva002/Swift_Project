
import SwiftUI
import SwiftData
import UIKit

struct DashboardView: View {

    // MARK: - Sign Out Callback

    var onSignOut: () -> Void = {}

    // MARK: - SwiftData

    @Query(sort: \Plant.createdAt, order: .reverse)
    private var plants: [Plant]

    // MARK: - ViewModel

    @StateObject private var viewModel = DashboardViewModel()

    // MARK: - State

    @State private var showAddPlant = false
    @State private var showProfile = false

    // MARK: - Body

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(alignment: .leading, spacing: 25) {

                    // MARK: - Welcome

                    VStack(alignment: .leading, spacing: 8) {

                        Text("Hello, Plant Lover! 👋")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Let's take care of your plants today.")
                            .foregroundStyle(.secondary)
                    }

                    // MARK: - Overview

                    VStack(alignment: .leading, spacing: 15) {

                        Text("Plant Overview")
                            .font(.title3)
                            .fontWeight(.bold)

                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 15
                        ) {

                            StatCard(
                                title: "Total Plants",
                                count: "\(plants.count)",
                                icon: "leaf.fill",
                                color: .green
                            )

                            StatCard(
                                title: "Needs Water Today",
                                count: "\(viewModel.needsWaterCount(for: plants))",
                                icon: "drop.fill",
                                color: .blue
                            )

                            StatCard(
                                title: "Watered Recently",
                                count: "\(viewModel.wateredRecentlyCount(for: plants))",
                                icon: "checkmark.circle.fill",
                                color: .teal
                            )

                            StatCard(
                                title: "Recently Added",
                                count: "\(viewModel.recentlyAddedCount(for: plants))",
                                icon: "plus.circle.fill",
                                color: .orange
                            )
                        }
                    }

                    // MARK: - My Plants

                    VStack(alignment: .leading, spacing: 15) {

                        HStack {

                            Text("My Plants")
                                .font(.title3)
                                .fontWeight(.bold)

                            Spacer()

                            NavigationLink {
                                PlantListView()
                            } label: {

                                Text("View All")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.green)
                            }
                        }

                        if plants.isEmpty {

                            // MARK: - Empty State

                            VStack(spacing: 12) {

                                Image(systemName: "leaf")
                                    .font(.system(size: 40))
                                    .foregroundStyle(.green)

                                Text("No Plants Added Yet")
                                    .font(.headline)

                                Text(
                                    "Start your plant collection by adding your first plant."
                                )
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)

                                Button("Add Your First Plant") {
                                    showAddPlant = true
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(.green)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(25)
                            .background(Color.green.opacity(0.08))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 16)
                            )

                        } else {

                            // MARK: - Recent Plants

                            ForEach(plants.prefix(3)) { plant in

                                NavigationLink {
                                    PlantDetailView(plant: plant)
                                } label: {

                                    HStack(spacing: 12) {

                                        // Plant Image

                                        if let imageData = plant.imageData,
                                           let uiImage = UIImage(data: imageData) {

                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 55, height: 55)
                                                .clipShape(
                                                    RoundedRectangle(
                                                        cornerRadius: 12
                                                    )
                                                )

                                        } else {

                                            Image(systemName: "leaf.fill")
                                                .font(.title2)
                                                .foregroundStyle(.green)
                                                .frame(width: 55, height: 55)
                                                .background(
                                                    Color.green.opacity(0.1)
                                                )
                                                .clipShape(
                                                    RoundedRectangle(
                                                        cornerRadius: 12
                                                    )
                                                )
                                        }

                                        // Plant Information

                                        VStack(
                                            alignment: .leading,
                                            spacing: 5
                                        ) {

                                            Text(plant.name)
                                                .font(.headline)
                                                .foregroundStyle(.primary)

                                            Text(plant.plantType)
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)

                                            Text(plant.location)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)

                                            Text(wateringStatus(for: plant))
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundStyle(
                                                    wateringStatusColor(for: plant)
                                                )
                                        }

                                        Spacer()

                                        Image(systemName: "chevron.right")
                                            .foregroundStyle(.secondary)
                                    }
                                    .padding()
                                    .background(
                                        Color(
                                            .secondarySystemGroupedBackground
                                        )
                                    )
                                    .clipShape(
                                        RoundedRectangle(cornerRadius: 12)
                                    )
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)

            // MARK: - Toolbar

            .toolbar {

                ToolbarItemGroup(placement: .topBarTrailing) {

                    Button {
                        showProfile = true
                    } label: {

                        Image(systemName: "person.crop.circle")
                            .font(.title3)
                            .foregroundStyle(.green)
                    }

                    Button {
                        showAddPlant = true
                    } label: {

                        Image(systemName: "plus")
                            .foregroundStyle(.green)
                    }
                }
            }

            // MARK: - Add Plant Sheet

            .sheet(isPresented: $showAddPlant) {
                AddPlantView()
            }

            // MARK: - Profile Sheet

            .sheet(isPresented: $showProfile) {

                ProfileView(
                    onSignOut: {
                        showProfile = false
                        onSignOut()
                    }
                )
            }
        }
    }

    // MARK: - Watering Status

    private func wateringStatus(for plant: Plant) -> String {

        let calendar = Calendar.current

        guard let nextDate = calendar.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) else {
            return "Unknown"
        }

        let today = calendar.startOfDay(for: Date())
        let nextWateringDay = calendar.startOfDay(for: nextDate)

        if nextWateringDay <= today {
            return "Needs Water Today"
        } else if let tomorrow = calendar.date(
            byAdding: .day,
            value: 1,
            to: today
        ), nextWateringDay <= tomorrow {
            return "Water Soon"
        } else {
            return "Healthy"
        }
    }

    // MARK: - Status Color

    private func wateringStatusColor(for plant: Plant) -> Color {

        switch wateringStatus(for: plant) {

        case "Needs Water Today":
            return .red

        case "Water Soon":
            return .orange

        case "Healthy":
            return .green

        default:
            return .secondary
        }
    }
}

// MARK: - Statistics Card

struct StatCard: View {

    let title: String
    let count: String
    let icon: String
    let color: Color

    var body: some View {

        VStack(alignment: .leading, spacing: 15) {

            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(count)
                .font(.largeTitle)
                .fontWeight(.bold)

            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            Color(.secondarySystemGroupedBackground)
        )
        .clipShape(
            RoundedRectangle(cornerRadius: 16)
        )
    }
}

// MARK: - Preview

#Preview {
    DashboardView()
        .modelContainer(for: Plant.self)
}
