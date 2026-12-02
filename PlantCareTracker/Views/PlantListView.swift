
import SwiftUI
import SwiftData
import UIKit

struct PlantListView: View {

    @Query(sort: \Plant.name)
    private var plants: [Plant]

    @StateObject private var viewModel = PlantListViewModel()

    // MARK: - Filtered Plants

    private var filteredPlants: [Plant] {
        viewModel.filteredPlants(from: plants)
    }

    // MARK: - Body

    var body: some View {

        VStack(spacing: 0) {

            // MARK: - Watering Status Filter

            ScrollView(.horizontal, showsIndicators: false) {

                HStack(spacing: 10) {

                    ForEach(viewModel.filterOptions, id: \.self) { option in

                        Button {
                            viewModel.selectedFilter = option
                        } label: {

                            Text(option)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .background(
                                    viewModel.selectedFilter == option
                                    ? Color.green
                                    : Color(.secondarySystemGroupedBackground)
                                )
                                .foregroundStyle(
                                    viewModel.selectedFilter == option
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

            // MARK: - Location and Type Filters

            HStack(spacing: 12) {

                // Location Filter

                VStack(alignment: .leading, spacing: 5) {

                    Text("Location")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Menu {

                        ForEach(viewModel.locationOptions, id: \.self) { location in

                            Button {
                                viewModel.selectedLocation = location
                            } label: {

                                if viewModel.selectedLocation == location {
                                    Label(location, systemImage: "checkmark")
                                } else {
                                    Text(location)
                                }
                            }
                        }

                    } label: {

                        HStack {

                            Text(viewModel.selectedLocation)
                                .lineLimit(1)

                            Spacer()

                            Image(systemName: "chevron.down")
                                .font(.caption)
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }

                // Plant Type Filter

                VStack(alignment: .leading, spacing: 5) {

                    Text("Plant Type")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Menu {

                        ForEach(viewModel.plantTypeOptions, id: \.self) { type in

                            Button {
                                viewModel.selectedPlantType = type
                            } label: {

                                if viewModel.selectedPlantType == type {
                                    Label(type, systemImage: "checkmark")
                                } else {
                                    Text(type)
                                }
                            }
                        }

                    } label: {

                        HStack {

                            Text(viewModel.selectedPlantType)
                                .lineLimit(1)

                            Spacer()

                            Image(systemName: "chevron.down")
                                .font(.caption)
                        }
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 12)

            // MARK: - Plant List

            Group {

                if filteredPlants.isEmpty {

                    ContentUnavailableView(
                        viewModel.emptyTitle,
                        systemImage: viewModel.emptyImage,
                        description: Text(viewModel.emptyDescription)
                    )

                } else {

                    List {

                        ForEach(filteredPlants) { plant in

                            NavigationLink {

                                PlantDetailView(plant: plant)

                            } label: {

                                HStack(spacing: 15) {

                                    // Plant Image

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
                                            .background(Color.green.opacity(0.1))
                                            .clipShape(
                                                RoundedRectangle(cornerRadius: 12)
                                            )
                                    }

                                    // Plant Information

                                    VStack(alignment: .leading, spacing: 6) {

                                        Text(plant.name)
                                            .font(.headline)
                                            .foregroundStyle(.primary)

                                        Text(plant.plantType)
                                            .font(.subheadline)
                                            .foregroundStyle(.secondary)

                                        Text(plant.location)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)

                                        Text(
                                            "Water every \(plant.wateringInterval) days"
                                        )
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    // Watering Status

                                    Image(
                                        systemName: viewModel.needsWater(plant)
                                        ? "drop.fill"
                                        : "checkmark.circle.fill"
                                    )
                                    .foregroundStyle(
                                        viewModel.needsWater(plant)
                                        ? .blue
                                        : .green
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

        // Search

        .searchable(
            text: $viewModel.searchText,
            prompt: "Search plants"
        )
    }
}

// MARK: - Preview

#Preview {

    NavigationStack {
        PlantListView()
    }
    .modelContainer(for: Plant.self)
}
