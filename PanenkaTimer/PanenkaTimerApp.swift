import SwiftUI
import UserNotifications

@main
struct PanenkaTimerApp: App {
    @StateObject private var timerStore: CookingTimerStore

    init() {
        UNUserNotificationCenter.current().delegate = NotificationService.shared
        _timerStore = StateObject(wrappedValue: CookingTimerStore())
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(timerStore)
                .preferredColorScheme(.dark)
        }
    }
}
