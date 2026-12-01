import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var auth: AuthController
    @Environment(\.scenePhase) private var scenePhase
    @StateObject var controller = DashboardController()

    var body: some View {
        NavigationStack {
            List {
                Section("Today") {
                    Text("Prayers: \(controller.today.prayersDone) / 5")
                    Text("Water: \(controller.today.waterMl) ml")
                    Text("Sleep: \(controller.today.sleepHours, specifier: "%.1f") hrs (\(controller.today.sleepQuality))")
                }

                Section("Trackers") {
                    NavigationLink("Namaz Tracker", destination: NamazView())
                    NavigationLink("Hydration Tracker", destination: HydrationView())
                    NavigationLink("Sleep Tracker", destination: SleepView())
                }

                Section("History (last 7 days)") {
                    if !controller.errorMessage.isEmpty {
                        Text(controller.errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                    } else if controller.history.isEmpty {
                        Text("No history yet. Pull down to refresh.")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    } else {
                        ForEach(controller.history) { day in
                            VStack(alignment: .leading) {
                                Text(day.id).bold()
                                Text("Prayers \(day.prayersDone)/5 • Water \(day.waterMl) ml • Sleep \(day.sleepHours, specifier: "%.1f") hrs")
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
            .navigationTitle("DailyPulse")
            .toolbar {
                Button("Logout") { auth.logout() }
            }
            .refreshable {
                await controller.load()
            }
            .onAppear {
                Task { await controller.load() }
            }
            .onChange(of: scenePhase) { newPhase in
                if newPhase == .active {
                    Task { await controller.load() }
                }
            }
        }
    }
}
