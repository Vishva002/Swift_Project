
import SwiftUI
import SwiftData
import UIKit

struct DashboardView: View {

    @Query private var plants: [Plant]

    @State private var showAddPlant = false

    // MARK: - Needs Water Count

    private var needsWaterCount: Int {

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        return plants.filter { plant in

            guard let nextDate = calendar.date(
                byAdding: .day,
                value: plant.wateringInterval,
                to: plant.lastWatered
            ) else {
                return false
            }

            return calendar.startOfDay(for: nextDate) <= today

        }.count
    }

    // MARK: - Watered Recently Count

    private var wateredRecentlyCount: Int {

        let calendar = Calendar.current

        guard let sevenDaysAgo = calendar.date(
            byAdding: .day,
            value: -7,
            to: Date()
        ) else {
            return 0
        }

        return plants.filter {

            $0.lastWatered >= sevenDaysAgo &&
            $0.lastWatered <= Date()

        }.count
    }

    // MARK: - Recently Added Count

    private var recentlyAddedCount: Int {

        let calendar = Calendar.current

        guard let sevenDaysAgo = calendar.date(
            byAdding: .day,
            value: -7,
            to: Date()
        ) else {
            return 0
        }

        return plants.filter {

            $0.createdAt >= sevenDaysAgo &&
            $0.createdAt <= Date()

        }.count
    }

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
                                title: "Needs Water",
                                count: "\(needsWaterCount)",
                                icon: "drop.fill",
                                color: .blue
                            )

                            StatCard(
                                title: "Watered Recently",
                                count: "\(wateredRecentlyCount)",
                                icon: "checkmark.circle.fill",
                                color: .teal
                            )

                            StatCard(
                                title: "Recently Added",
                                count: "\(recentlyAddedCount)",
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

                                Text("Start your plant collection by adding your first plant.")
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

                            // MARK: - Plant List Preview

                            ForEach(plants.prefix(3)) { plant in

                                NavigationLink {

                                    PlantDetailView(plant: plant)

                                } label: {

                                    HStack(spacing: 12) {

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

                ToolbarItem(placement: .topBarTrailing) {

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
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Preview

#Preview {

    DashboardView()
        .modelContainer(for: Plant.self)
}
