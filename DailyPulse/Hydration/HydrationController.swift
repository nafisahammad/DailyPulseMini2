import Foundation

@MainActor
class HydrationController: ObservableObject {
    @Published var waterMl = 0
    let goal = 2500

    var progress: Double {
        min(Double(waterMl) / Double(goal), 1.0)
    }

    func load() async {
        let record = await FirebaseService.shared.loadToday()
        waterMl = record.waterMl
    }

    func add(_ ml: Int) {
        waterMl += ml
        save()
    }

    func reset() {
        waterMl = 0
        save()
    }

    private func save() {
        Task {
            try? await FirebaseService.shared.saveToday(["waterMl": waterMl])
        }
    }
}
