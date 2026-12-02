
import SwiftUI

struct AppLaunchView: View {

    @State private var showAuthentication = false

    var body: some View {
        Group {
            if showAuthentication {
                AuthenticationGateView()
            } else {
                SplashView()
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(2))
            showAuthentication = true
        }
    }
}

#Preview {
    AppLaunchView()
}

