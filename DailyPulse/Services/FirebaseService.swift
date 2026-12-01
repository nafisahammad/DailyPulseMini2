import Foundation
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

    // Last 7 days, newest first
    func loadHistory() async -> [DailyRecord] {
        guard let days = daysCollection() else { return [] }
        do {
            let snapshot = try await days
                .order(by: FieldPath.documentID(), descending: true)
                .limit(to: 7)
                .getDocuments()
            return snapshot.documents.map { DailyRecord(id: $0.documentID, data: $0.data()) }
        } catch {
            return []
        }
    }

    // ---------- REST API ----------
    func fetchPrayerTimes() async throws -> PrayerTimes {
        let urlString = "https://api.aladhan.com/v1/timingsByCity?city=Khulna&country=Bangladesh&method=1&school=1"
        let url = URL(string: urlString)!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(PrayerResponse.self, from: data)
        return response.data.timings
    }
}
