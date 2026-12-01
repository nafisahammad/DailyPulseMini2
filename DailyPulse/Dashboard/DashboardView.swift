import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var auth: AuthController
    @StateObject var controller = DashboardController()

    var body: some View {
        NavigationView {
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
                    ForEach(controller.history) { day in
                        VStack(alignment: .leading) {
                            Text(day.id).bold()
                            Text("Prayers \(day.prayersDone)/5 • Water \(day.waterMl) ml • Sleep \(day.sleepHours, specifier: "%.1f") hrs")
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("DailyPulse")
            .toolbar {
                Button("Logout") { auth.logout() }
            }
            .onAppear {
                Task { await controller.load() }
            }
        }
    }
}
