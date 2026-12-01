import Foundation

@MainActor
class DashboardController: ObservableObject {
    @Published var today = DailyRecord()
    @Published var history: [DailyRecord] = []

    func load() async {
        today = await FirebaseService.shared.loadToday()
        history = await FirebaseService.shared.loadHistory()
    }
}
