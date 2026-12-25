import SwiftUI

private enum AOW { static let gold = Color(red: 0.83, green: 0.69, blue: 0.42); static let bg = Color(red: 0.055, green: 0.052, blue: 0.047); static let panel = Color(red: 0.12, green: 0.11, blue: 0.095) }

struct ContentView: View {
    @EnvironmentObject var store: WisdomStore
    @State private var tab = 0
    var body: some View {
        TabView(selection: $tab) {
            DailyView().tabItem { Label("Daily", systemImage: "sun.max") }.tag(0)
            ChaptersView().tabItem { Label("Chapters", systemImage: "books.vertical") }.tag(1)
            SavedView().tabItem { Label("Saved", systemImage: "star") }.tag(2)
            SettingsView().tabItem { Label("Settings", systemImage: "gearshape") }.tag(3)
        }
        .tint(AOW.gold).background(AOW.bg).preferredColorScheme(.dark)
    }
}

struct DailyView: View {
    @EnvironmentObject var store: WisdomStore
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 7) {
                        Text("◈ THE ART OF WAR").font(.system(size: 11, weight: .bold, design: .rounded)).tracking(3).foregroundStyle(AOW.gold)
                        Text("THE ART\nOF WAR").font(.system(size: 43, weight: .regular, design: .serif)).multilineTextAlignment(.center).lineSpacing(-5)
                        Text("DISCIPLINE · STRATEGY · WISDOM").font(.system(size: 9, weight: .medium)).tracking(2).foregroundStyle(.secondary)
                    }.padding(.top, 12)
                    if let lesson = store.today {
                        VStack(spacing: 18) {
                            HStack { Text("DAY \(String(format: "%03d", lesson.day))"); Spacer(); Text(lesson.chapter.uppercased()).lineLimit(1).minimumScaleFactor(0.7) }.font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(AOW.gold)
                            Text(lesson.title.uppercased()).font(.system(size: 11, weight: .bold)).tracking(2).foregroundStyle(AOW.gold).multilineTextAlignment(.center)
                            Text("“\(lesson.quote)”").font(.system(size: 25, design: .serif)).multilineTextAlignment(.center).lineSpacing(5).padding(.vertical, 5)
                            Divider().overlay(AOW.gold.opacity(0.4))
                            VStack(alignment: .leading, spacing: 8) { sectionLabel("THE MODERN MEANING"); Text(lesson.meaning).font(.system(size: 15)).foregroundStyle(Color.white.opacity(0.83)).lineSpacing(5) }
                            VStack(alignment: .leading, spacing: 8) { sectionLabel("APPLY THIS TODAY"); Text(lesson.practice).font(.system(size: 14)).lineSpacing(4) }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(AOW.gold.opacity(0.09)).overlay(alignment: .leading) { Rectangle().fill(AOW.gold).frame(width: 2) }
                            HStack {
                                Button { store.toggleSaved(lesson) } label: { Label(store.savedDays.contains(lesson.day) ? "Saved" : "Save lesson", systemImage: store.savedDays.contains(lesson.day) ? "star.fill" : "star") }.buttonStyle(.bordered).tint(AOW.gold)
                                Spacer()
                                Button { store.next() } label: { Label("Next lesson", systemImage: "arrow.right") }.buttonStyle(.borderedProminent).tint(AOW.gold).foregroundStyle(.black)
                            }
                        }.padding(21).background(LinearGradient(colors: [AOW.panel, AOW.bg], startPoint: .topLeading, endPoint: .bottomTrailing)).clipShape(RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(AOW.gold.opacity(0.5), lineWidth: 1))
                    }
                    Text("Original daily reflections inspired by the strategic ideas in Sun Tzu’s ancient text. Not a direct translation.").font(.system(size: 10)).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 10)
                }.padding(.horizontal, 17).padding(.bottom, 28)
            }.background(AOW.bg).toolbar(.hidden, for: .navigationBar)
        }
    }
    private func sectionLabel(_ text: String) -> some View { Text(text).font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(AOW.gold) }
}

struct ChaptersView: View {
    @EnvironmentObject var store: WisdomStore
    var body: some View {
        NavigationStack {
            List {
                ForEach(1...13, id: \.self) { n in
                    Section("CHAPTER \(n)") {
                        ForEach(store.lessons.filter { $0.chapterNumber == n }) { lesson in
                            NavigationLink { LessonDetailView(lesson: lesson) } label: {
                                VStack(alignment: .leading, spacing: 4) { Text(lesson.title).font(.system(.body, design: .serif)); Text("DAY \(String(format: "%03d", lesson.day)) · \(lesson.chapter)").font(.caption2).foregroundStyle(AOW.gold) }
                            }
                        }
                    }.listRowBackground(AOW.panel)
                }
            }.scrollContentBackground(.hidden).background(AOW.bg).navigationTitle("The thirteen chapters")
        }
    }
}
struct LessonDetailView: View {
    @EnvironmentObject var store: WisdomStore
    let lesson: Lesson
    var body: some View {
        ScrollView { VStack(alignment: .leading, spacing: 18) {
            Text("DAY \(String(format: "%03d", lesson.day)) · \(lesson.chapter.uppercased())").font(.caption.bold()).tracking(1).foregroundStyle(AOW.gold)
            Text(lesson.title).font(.largeTitle).fontDesign(.serif)
            Text("“\(lesson.quote)”").font(.title2).fontDesign(.serif)
            Text("THE MODERN MEANING").font(.caption.bold()).tracking(2).foregroundStyle(AOW.gold)
            Text(lesson.meaning)
            Text("APPLY THIS TODAY").font(.caption.bold()).tracking(2).foregroundStyle(AOW.gold)
            Text(lesson.practice)
            Button { store.toggleSaved(lesson) } label: { Label(store.savedDays.contains(lesson.day) ? "Remove saved lesson" : "Save lesson", systemImage: "star") }.buttonStyle(.bordered).tint(AOW.gold)
        }.padding(22)}.background(AOW.bg).navigationTitle("Daily wisdom").navigationBarTitleDisplayMode(.inline)
    }
}
struct SavedView: View {
    @EnvironmentObject var store: WisdomStore
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.lessons.filter { store.savedDays.contains($0.day) }) { lesson in
                    NavigationLink { LessonDetailView(lesson: lesson) } label: { VStack(alignment: .leading, spacing: 5) { Text(lesson.title).font(.system(.body, design: .serif)); Text("DAY \(lesson.day) · \(lesson.chapter)").font(.caption2).foregroundStyle(AOW.gold) } }.listRowBackground(AOW.panel)
                }
                if store.savedDays.isEmpty { Text("Your saved lessons will appear here.").foregroundStyle(.secondary).listRowBackground(AOW.panel) }
            }.scrollContentBackground(.hidden).background(AOW.bg).navigationTitle("Your saved wisdom")
        }
    }
}
struct SettingsView: View {
    @EnvironmentObject var store: WisdomStore
    var body: some View {
        NavigationStack {
            Form {
                Section("DAILY REMINDER") {
                    Toggle("Daily wisdom notification", isOn: Binding(get: { store.notificationEnabled }, set: { store.setNotification($0) }))
                    DatePicker("Delivery time", selection: Binding(get: { Calendar.current.date(from: DateComponents(hour: store.notificationHour, minute: store.notificationMinute)) ?? Date() }, set: { let c = Calendar.current.dateComponents([.hour,.minute], from: $0); store.setTime(hour: c.hour ?? 7, minute: c.minute ?? 0) }), displayedComponents: .hourAndMinute).disabled(!store.notificationEnabled)
                    Text("Default reminder: 7:00 am. Notifications are scheduled on your iPhone and do not require an internet connection.").font(.footnote).foregroundStyle(.secondary)
                }
                Section("ABOUT") {
                    LabeledContent("Daily lessons", value: "365")
                    LabeledContent("Chapters", value: "13")
                    LabeledContent("Internet required", value: "No")
                    Text("Original reflections inspired by Sun Tzu’s The Art of War. This app is an independent study companion, not a direct translation.").font(.footnote).foregroundStyle(.secondary)
                }
            }.scrollContentBackground(.hidden).background(AOW.bg).navigationTitle("Settings")
        }
    }
}
