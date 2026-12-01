import SwiftUI
import FirebaseCore

@main
struct DailyPulseApp: App {
    @StateObject var auth = AuthController()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            if auth.isLoggedIn {
                DashboardView()
                    .environmentObject(auth)
            } else {
                AuthView()
                    .environmentObject(auth)
            }
        }
    }
}
