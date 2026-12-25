import Foundation
import Combine
import UserNotifications

struct Lesson: Codable, Identifiable, Hashable {
    let day: Int
    let chapter: String
    let chapterNumber: Int
    let title: String
    let quote: String
    let meaning: String
    let practice: String
    var id: Int { day }
}

@MainActor final class WisdomStore: ObservableObject {
    @Published var lessons: [Lesson] = []
    @Published var selectedDay: Int = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
    @Published var savedDays: Set<Int> = Set(UserDefaults.standard.array(forKey: "savedDays") as? [Int] ?? [])
    @Published var notificationEnabled = UserDefaults.standard.bool(forKey: "notificationEnabled")
    @Published var notificationHour = UserDefaults.standard.object(forKey: "notificationHour") as? Int ?? 7
    @Published var notificationMinute = UserDefaults.standard.object(forKey: "notificationMinute") as? Int ?? 0

    init() {
        if let url = Bundle.main.url(forResource: "lessons", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Lesson].self, from: data) { lessons = decoded }
        selectedDay = min(max(selectedDay, 1), 365)
        if notificationEnabled { scheduleNotification() }
    }
    var today: Lesson? { lessons.first(where: { $0.day == selectedDay }) }
    func select(_ lesson: Lesson) { selectedDay = lesson.day }
    func next() { selectedDay = selectedDay == 365 ? 1 : selectedDay + 1 }
    func toggleSaved(_ lesson: Lesson) {
        if savedDays.contains(lesson.day) { savedDays.remove(lesson.day) } else { savedDays.insert(lesson.day) }
        UserDefaults.standard.set(Array(savedDays), forKey: "savedDays")
    }
    func setNotification(_ enabled: Bool) {
        notificationEnabled = enabled
        UserDefaults.standard.set(enabled, forKey: "notificationEnabled")
        if enabled {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                DispatchQueue.main.async {
                    if granted { self.scheduleNotification() }
                    else { self.notificationEnabled = false; UserDefaults.standard.set(false, forKey: "notificationEnabled") }
                }
            }
        } else { UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyWisdom"]) }
    }
    func setTime(hour: Int, minute: Int) {
        notificationHour = hour; notificationMinute = minute
        UserDefaults.standard.set(hour, forKey: "notificationHour")
        UserDefaults.standard.set(minute, forKey: "notificationMinute")
        if notificationEnabled { scheduleNotification() }
    }
    private func scheduleNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Your daily Art of War wisdom"
        content.body = "Your next daily lesson in strategy, discipline and wisdom is ready."
        content.sound = .default
        var components = DateComponents(); components.hour = notificationHour; components.minute = notificationMinute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "dailyWisdom", content: content, trigger: trigger)
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dailyWisdom"])
        UNUserNotificationCenter.current().add(request)
    }
}
