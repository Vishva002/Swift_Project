
import SwiftUI
import SwiftData
import UIKit

struct PlantListView: View {

    @Query(sort: \Plant.name) private var plants: [Plant]

    @State private var searchText = ""
    @State private var selectedFilter = "All"

    // MARK: - Filter Options

    private let filterOptions = [
        "All",
        "Needs Water",
        "Healthy"
    ]

    // MARK: - Filtered Plants

    private var filteredPlants: [Plant] {

        let searchFiltered = plants.filter { plant in

            searchText.isEmpty ||
            plant.name.localizedCaseInsensitiveContains(searchText) ||
            plant.plantType.localizedCaseInsensitiveContains(searchText)
        }

        switch selectedFilter {

        case "Needs Water":

            return searchFiltered.filter { needsWater($0) }

        case "Healthy":

            return searchFiltered.filter { !needsWater($0) }

        default:

            return searchFiltered
        }
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            // MARK: - Filter Options

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 10) {

                    ForEach(filterOptions, id: \.self) { option in

                        Button {

                            selectedFilter = option

                        } label: {

                            Text(option)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(
                                    selectedFilter == option
                                    ? Color.green
                                    : Color(.secondarySystemGroupedBackground)
                                )
                                .foregroundStyle(
                                    selectedFilter == option
                                    ? .white
                                    : .primary
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 12)
            }

            // MARK: - Plant List

            Group {

                if filteredPlants.isEmpty {

                    ContentUnavailableView(
                        emptyTitle,
                        systemImage: emptyImage,
                        description: Text(emptyDescription)
                    )

                } else {

                    List {

                        ForEach(filteredPlants) { plant in

                            NavigationLink {

                                PlantDetailView(plant: plant)

                            } label: {

                                HStack(spacing: 15) {

                                    // MARK: - Plant Image

                                    if let imageData = plant.imageData,
                                       let uiImage = UIImage(data: imageData) {

                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 65, height: 65)
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 12)
                                            )

                                    } else {

                                        Image(systemName: "leaf.fill")
                                            .font(.system(size: 28))
                                            .foregroundStyle(.green)
                                            .frame(width: 65, height: 65)
                                            .background(
                                                Color.green.opacity(0.1)
                                            )
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 12)
                                            )
                                    }

                                    // MARK: - Plant Information

                                    VStack(alignment: .leading, spacing: 6) {

                                        Text(plant.name)
                                            .font(.headline)
                                            .foregroundStyle(.primary)

                                        Text(plant.plantType)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)

                                        Text(
                                            "Water every \(plant.wateringInterval) days"
                                        )
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    // MARK: - Watering Status

                                    Image(
                                        systemName: needsWater(plant)
                                        ? "drop.fill"
                                        : "checkmark.circle.fill"
                                    )
                                    .foregroundStyle(
                                        needsWater(plant) ? .blue : .green
                                    )
                                }
                                .padding(.vertical, 6)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
        }
        .navigationTitle("My Plants")
        .navigationBarTitleDisplayMode(.large)

        // MARK: - Search

        .searchable(
            text: $searchText,
            prompt: "Search plants"
        )
    }

    // MARK: - Empty State

    private var emptyTitle: String {

        if !searchText.isEmpty {
            return "No Results Found"
        }

        if selectedFilter == "Needs Water" {
            return "No Plants Need Water"
        }

        if selectedFilter == "Healthy" {
            return "No Healthy Plants"
        }

        return "No Plants Yet"
    }

    private var emptyImage: String {

        selectedFilter == "Needs Water"
        ? "drop"
        : "leaf"
    }

    private var emptyDescription: String {

        if !searchText.isEmpty {
            return "Try searching with another plant name or type."
        }

        if selectedFilter == "Needs Water" {
            return "All your plants are doing well!"
        }

        if selectedFilter == "Healthy" {
            return "No healthy plants found."
        }

        return "Add a plant to see it here."
    }

    // MARK: - Needs Water Calculation

    private func needsWater(_ plant: Plant) -> Bool {

        let calendar = Calendar.current

        guard let nextWateringDate = calendar.date(
            byAdding: .day,
            value: plant.wateringInterval,
            to: plant.lastWatered
        ) else {

            return false
        }

        return calendar.startOfDay(for: nextWateringDate) <=
               calendar.startOfDay(for: Date())
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {

        PlantListView()
    }
    .modelContainer(for: Plant.self)
}
