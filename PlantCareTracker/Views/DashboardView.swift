
import SwiftUI

struct DashboardView: View {

    var body: some View {

        NavigationStack {

            VStack(spacing: 20) {

                Image(systemName: "leaf.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(.green)

                Text("Welcome to Plant Care Tracker!")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Your plants are waiting for you.")
                    .foregroundStyle(.secondary)

                Spacer()

                Text("Dashboard Coming Soon!")
                    .font(.headline)
                    .foregroundStyle(.green)

                Spacer()
            }
            .padding()
            .navigationTitle("Dashboard")
        }
    }
}

#Preview {
    DashboardView()
}
