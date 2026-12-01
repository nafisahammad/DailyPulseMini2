import Foundation
import CoreLocation
import FirebaseAuth
import FirebaseFirestore

class FirebaseService {
    static let shared = FirebaseService()
    private let db = Firestore.firestore()

    // ---------- Auth ----------
    var isLoggedIn: Bool {
        Auth.auth().currentUser != nil
    }

    func signUp(email: String, password: String) async throws {
        try await Auth.auth().createUser(withEmail: email, password: password)
    }

    func login(email: String, password: String) async throws {
        try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func logout() {
        try? Auth.auth().signOut()
    }

    // ---------- Firestore ----------
    // Path: users / {uid} / days / {date}
    private func daysCollection() -> CollectionReference? {
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        return db.collection("users").document(uid).collection("days")
    }

    func todayKey() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    // Saves only the fields you pass in (merge keeps the other fields)
    func saveToday(_ data: [String: Any]) async throws {
        guard let days = daysCollection() else { return }
        try await days.document(todayKey()).setData(data, merge: true)
    }

    func loadToday() async -> DailyRecord {
        guard let days = daysCollection() else { return DailyRecord() }
        do {
            let snapshot = try await days.document(todayKey()).getDocument()
            return DailyRecord(id: todayKey(), data: snapshot.data() ?? [:])
        } catch {
            return DailyRecord(id: todayKey())
        }
    }

    // Last 7 days (excluding today), newest first
    func loadHistory() async throws -> [DailyRecord] {
        guard let days = daysCollection() else { return [] }
        let today = todayKey()
        let snapshot = try await days.getDocuments()
        let records = snapshot.documents
            .filter { $0.documentID != today }
            .map { DailyRecord(id: $0.documentID, data: $0.data()) }
            .sorted { $0.id > $1.id }
        return Array(records.prefix(7))
    }

    // ---------- REST API ----------
    enum PrayerAPIError: LocalizedError {
        case apiMessage(String)
        case serverError

        var errorDescription: String? {
            switch self {
            case .apiMessage(let message):
                return message
            case .serverError:
                return "Could not load prayer times. Please check the location and try again."
            }
        }
    }

    func fetchPrayerTimes(city: String = "Khulna", country: String = "") async throws -> PrayerTimes {
        let trimmedCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCountry = country.trimmingCharacters(in: .whitespacesAndNewlines)

        let coordinate = try await geocodeLocation(city: trimmedCity, country: trimmedCountry)

        var components = URLComponents(string: "https://api.aladhan.com/v1/timings")!
        components.queryItems = [
            URLQueryItem(name: "latitude", value: String(coordinate.latitude)),
            URLQueryItem(name: "longitude", value: String(coordinate.longitude)),
            URLQueryItem(name: "method", value: "1"),
            URLQueryItem(name: "school", value: "1")
        ]

        guard let url = components.url else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            if let apiError = try? JSONDecoder().decode(PrayerErrorResponse.self, from: data),
               !apiError.data.isEmpty {
                throw PrayerAPIError.apiMessage(apiError.data)
            }
            throw PrayerAPIError.serverError
        }
        let decoded = try JSONDecoder().decode(PrayerResponse.self, from: data)
        return decoded.data.timings
    }

    private func geocodeLocation(city: String, country: String) async throws -> CLLocationCoordinate2D {
        let query = country.isEmpty ? city : "\(city), \(country)"
        let placemarks: [CLPlacemark]
        do {
            placemarks = try await CLGeocoder().geocodeAddressString(query)
        } catch let clError as CLError where clError.code == .network {
            throw clError
        } catch {
            throw PrayerAPIError.apiMessage("City not found: \(query)")
        }

        guard let placemark = placemarks.first,
              let coordinate = placemark.location?.coordinate,
              placemark.locality != nil || placemark.subAdministrativeArea != nil || placemark.administrativeArea != nil else {
            throw PrayerAPIError.apiMessage("Please enter a valid city name.")
        }

        if !country.isEmpty && !countryMatches(input: country, placemark: placemark) {
            let foundCountry = placemark.country ?? "another country"
            throw PrayerAPIError.apiMessage("\"\(city)\" was found in \(foundCountry), not \(country).")
        }

        return coordinate
    }

    private func countryMatches(input: String, placemark: CLPlacemark) -> Bool {
        let normalized = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let country = placemark.country?.lowercased(), country.contains(normalized) {
            return true
        }
        if let iso = placemark.isoCountryCode?.lowercased() {
            if iso == normalized { return true }
            let aliases: [String: String] = ["uk": "gb", "usa": "us", "uae": "ae"]
            if aliases[normalized] == iso { return true }
        }
        return false
    }
}
