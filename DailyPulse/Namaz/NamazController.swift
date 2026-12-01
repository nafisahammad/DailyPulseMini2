import Foundation

@MainActor
class NamazController: ObservableObject {
    @Published var times: PrayerTimes?
    @Published var done: [String: Bool] = [:]
    @Published var message = ""

    let names = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]

    func load() async {
        do {
            times = try await FirebaseService.shared.fetchPrayerTimes()
        } catch {
            message = "Could not load prayer times"
        }
        let record = await FirebaseService.shared.loadToday()
        done = record.prayers
    }

    func toggle(_ name: String) {
        done[name] = !(done[name] ?? false)
        Task {
            try? await FirebaseService.shared.saveToday(["prayers": done])
        }
    }
}
