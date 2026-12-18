import SwiftUI
import AVFoundation
import UserNotifications

struct Step: Identifiable { let id = UUID(); let title: String; let minutes: Double }
struct ContentView: View {
    @State private var weight = 600.0
    @State private var running = false
    @State private var startedAt: Date? = UserDefaults.standard.object(forKey: "startedAt") as? Date
    @State private var now = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var steps: [Step] {
        let base = weight / 600.0
        return [Step(title: "Opeč první stranu", minutes: 4*base),
                Step(title: "Otoč – druhá strana", minutes: 4*base),
                Step(title: "Otoč na bok", minutes: 2*base),
                Step(title: "Otoč na druhý bok", minutes: 2*base),
                Step(title: "Nech odpočinout pod alobalem", minutes: 8)]
    }
    var elapsed: Double { guard let s = startedAt else { return 0 }; return now.timeIntervalSince(s) }
    var current: (Int, Double) {
        var acc = 0.0
        for (i, st) in steps.enumerated() { let d = st.minutes*60; if elapsed < acc+d { return (i, acc+d-elapsed) }; acc += d }
        return (steps.count, 0)
    }
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 4) { Text("🥩 Panenka").font(.largeTitle.bold()); Text("pro Maxe").font(.headline).foregroundStyle(.secondary) }
            if startedAt == nil {
                Text("Váha: \(Int(weight)) g")
                Slider(value: $weight, in: 300...1000, step: 50)
                Button("Start") { start() }.buttonStyle(.borderedProminent).font(.title2)
            } else if current.0 < steps.count {
                Text(steps[current.0].title).font(.title2).multilineTextAlignment(.center)
                Text(time(current.1)).font(.system(size: 72, weight: .bold, design: .rounded)).monospacedDigit()
                if current.0+1 < steps.count { Text("Další: \(steps[current.0+1].title)").foregroundStyle(.secondary) }
                Button("Reset", role: .destructive) { reset() }
            } else {
                Text("Hotovo! Dobrou chuť 🎉").font(.title)
                Button("Znovu") { reset() }.buttonStyle(.borderedProminent)
            }
        }.padding()
        .onReceive(timer) { now = $0; checkStep() }
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
    }
    func time(_ s: Double) -> String { String(format: "%d:%02d", Int(s)/60, Int(s)%60) }
    func start() {
        startedAt = Date(); UserDefaults.standard.set(startedAt, forKey: "startedAt")
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        var acc = 0.0
        for st in steps { acc += st.minutes*60
            let c = UNMutableNotificationContent(); c.title = "Panenka"; c.body = st.title + " – hotovo, další krok!"; c.sound = .default
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString, content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: acc, repeats: false)))
        }
    }
    func reset() { startedAt = nil; UserDefaults.standard.removeObject(forKey: "startedAt"); UNUserNotificationCenter.current().removeAllPendingNotificationRequests() }
    func checkStep() {}
}
