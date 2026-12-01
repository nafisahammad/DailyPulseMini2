import Foundation

@MainActor
class SleepController: ObservableObject {
    @Published var hours = 7.0
    @Published var quality = "Good"
    @Published var message = ""

    let qualities = ["Poor", "Okay", "Good", "Great"]

    func load() async {
        let record = await FirebaseService.shared.loadToday()
        if record.sleepHours > 0 {
            hours = record.sleepHours
            quality = record.sleepQuality
        }
    }

    func save() async {
        do {
            try await FirebaseService.shared.saveToday([
                "sleepHours": hours,
                "sleepQuality": quality
            ])
            message = "Saved!"
        } catch {
            message = "Could not save"
        }
    }
}
