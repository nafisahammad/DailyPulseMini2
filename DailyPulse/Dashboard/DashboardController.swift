import Foundation

@MainActor
class DashboardController: ObservableObject {
    @Published var today = DailyRecord()
    @Published var history: [DailyRecord] = []
    @Published var errorMessage = ""

    func load() async {
        errorMessage = ""
        today = await FirebaseService.shared.loadToday()
        do {
            history = try await FirebaseService.shared.loadHistory()
        } catch {
            history = []
            errorMessage = "Could not load history: \(error.localizedDescription)"
        }
    }
}
