import Foundation

@MainActor
class HydrationController: ObservableObject {
    @Published var waterMl = 0
    @Published var goal: Int
    @Published var customAmount = ""
    @Published var goalInput: String
    @Published var message = ""

    private let goalKey = "hydration.goal"

    init() {
        let savedGoal = UserDefaults.standard.integer(forKey: goalKey)
        let initialGoal = savedGoal > 0 ? savedGoal : 2500
        goal = initialGoal
        goalInput = String(initialGoal)
    }

    var progress: Double {
        guard goal > 0 else { return 0 }
        return min(Double(waterMl) / Double(goal), 1.0)
    }

    var validCustomAmount: Int? {
        guard let value = Int(customAmount.trimmingCharacters(in: .whitespacesAndNewlines)),
              value > 0 else {
            return nil
        }
        return value
    }

    var validGoalInput: Int? {
        guard let value = Int(goalInput.trimmingCharacters(in: .whitespacesAndNewlines)),
              value > 0 else {
            return nil
        }
        return value
    }

    func load() async {
        let record = await FirebaseService.shared.loadToday()
        waterMl = record.waterMl
    }

    func add(_ ml: Int) {
        guard ml > 0 else { return }
        waterMl += ml
        message = ""
        save()
    }

    func addCustom() {
        guard let amount = validCustomAmount else {
            message = "Enter a valid amount in ml."
            return
        }
        customAmount = ""
        add(amount)
    }

    func updateGoal() {
        guard let newGoal = validGoalInput else {
            message = "Enter a valid daily target in ml."
            return
        }
        goal = newGoal
        goalInput = String(newGoal)
        UserDefaults.standard.set(newGoal, forKey: goalKey)
        message = "Daily target updated to \(newGoal) ml"
    }

    func reset() {
        waterMl = 0
        message = ""
        save()
    }

    private func save() {
        Task {
            try? await FirebaseService.shared.saveToday(["waterMl": waterMl])
        }
    }
}
