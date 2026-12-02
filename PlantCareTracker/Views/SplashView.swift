
import SwiftUI

struct SplashView: View {

    @State private var isAnimating = false

    var body: some View {
        ZStack {

            Color(
                red: 0.91,
                green: 0.96,
                blue: 0.91
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {

                // App Logo
                Image("PlantLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .scaleEffect(isAnimating ? 1.0 : 0.75)
                    .shadow(
                        color: .green.opacity(0.2),
                        radius: 15,
                        x: 0,
                        y: 8
                    )

                // App Name
                Text("Plant Care Tracker")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        Color(
                            red: 0.15,
                            green: 0.42,
                            blue: 0.22
                        )
                    )

                // Tagline
                Text("Grow healthy, beautiful plants")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Loading Indicator
                ProgressView()
                    .tint(.green)
                    .scaleEffect(1.2)
                    .padding(.top, 20)
            }
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.0)
                .repeatForever(autoreverses: true)
            ) {
                isAnimating = true
            }
        }
    }
}

#Preview {
    SplashView()
}
