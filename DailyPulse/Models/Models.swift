import Foundation

// One day of data (this is what we save in Firestore)
struct DailyRecord: Identifiable {
    var id = ""                       // the date, e.g. "2026-12-01"
    var prayers: [String: Bool] = [:] // "Fajr": true ...
    var waterMl = 0
    var sleepHours = 0.0
    var sleepQuality = "Good"

    var prayersDone: Int {
        prayers.values.filter { $0 }.count
    }

    init(id: String = "", data: [String: Any] = [:]) {
        self.id = id
        prayers = data["prayers"] as? [String: Bool] ?? [:]
        waterMl = (data["waterMl"] as? NSNumber)?.intValue ?? 0
        sleepHours = (data["sleepHours"] as? NSNumber)?.doubleValue ?? 0
        sleepQuality = data["sleepQuality"] as? String ?? "Good"
    }
}

// The JSON from the prayer times API
struct PrayerResponse: Decodable {
    let data: PrayerData
}

struct PrayerData: Decodable {
    let timings: PrayerTimes
}

struct PrayerTimes: Decodable {
    let Fajr: String
    let Dhuhr: String
    let Asr: String
    let Maghrib: String
    let Isha: String

    func time(for name: String) -> String {
        switch name {
        case "Fajr": return Fajr
        case "Dhuhr": return Dhuhr
        case "Asr": return Asr
        case "Maghrib": return Maghrib
        default: return Isha
        }
    }
}

struct PrayerErrorResponse: Decodable {
    let data: String
}
