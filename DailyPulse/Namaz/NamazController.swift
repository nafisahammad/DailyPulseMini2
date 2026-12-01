import Foundation

@MainActor
class NamazController: ObservableObject {
    @Published var times: PrayerTimes?
    @Published var done: [String: Bool] = [:]
    @Published var message = ""
    @Published var isLoading = false

    @Published var city: String
    @Published var country: String
    @Published var activeLocation: String

    let names = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]

    private let cityKey = "namaz.city"
    private let countryKey = "namaz.country"

    init() {
        let savedCity = UserDefaults.standard.string(forKey: cityKey) ?? "Khulna"
        let savedCountry = UserDefaults.standard.string(forKey: countryKey) ?? "Bangladesh"
        city = savedCity
        country = savedCountry
        activeLocation = Self.formatLocation(city: savedCity, country: savedCountry)
    }

    func load() async {
        let savedCity = UserDefaults.standard.string(forKey: cityKey) ?? "Khulna"
        let savedCountry = UserDefaults.standard.string(forKey: countryKey) ?? "Bangladesh"
        await fetchTimes(city: savedCity, country: savedCountry)

        let record = await FirebaseService.shared.loadToday()
        done = record.prayers
    }

    func updateLocation() async {
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedCity.isEmpty else {
            message = "Please enter a city name"
            return
        }

        city = trimmedCity
        country = trimmedCountry

        await fetchTimes(city: trimmedCity, country: trimmedCountry, persistOnSuccess: true)
    }

    private func fetchTimes(city: String, country: String, persistOnSuccess: Bool = false) async {
        let label = Self.formatLocation(city: city, country: country)
        isLoading = true
        message = ""
        do {
            times = try await FirebaseService.shared.fetchPrayerTimes(city: city, country: country)
            activeLocation = label
            if persistOnSuccess {
                UserDefaults.standard.set(city, forKey: cityKey)
                UserDefaults.standard.set(country, forKey: countryKey)
            }
        } catch {
            message = error.localizedDescription
        }
        isLoading = false
    }

    private static func formatLocation(city: String, country: String) -> String {
        country.isEmpty ? city : "\(city), \(country)"
    }

    func toggle(_ name: String) {
        done[name] = !(done[name] ?? false)
        Task {
            try? await FirebaseService.shared.saveToday(["prayers": done])
        }
    }
}
