import Foundation
import UserNotifications

final class NotificationService: NSObject, CookingNotificationScheduling, UNUserNotificationCenterDelegate {
    static let shared = NotificationService()
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleNotifications(for session: CookingSession, from now: Date) {
        cancelNotifications()
        guard session.isRunning, let currentDeadline = session.stepEndsAt else { return }

        var deadline = currentDeadline
        for completedIndex in session.currentStepIndex..<session.steps.count {
            let content = UNMutableNotificationContent()
            content.sound = .default
            content.threadIdentifier = "panenka-cooking"
            if completedIndex == session.steps.count - 1 {
                content.title = "Panenka je připravená"
                content.body = "Odpočinek je hotový. Dobrou chuť, Maxi!"
            } else {
                let upcoming = session.steps[completedIndex + 1]
                content.title = completedIndex == 0 ? "Čas otočit maso" : "Další krok"
                content.body = "Krok \(completedIndex + 2): \(upcoming.title) — \(upcoming.instruction)"
            }

            let interval = max(1, deadline.timeIntervalSince(now))
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            let identifier = "panenka.timer.step.\(completedIndex)"
            center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            if completedIndex + 1 < session.steps.count {
                deadline = deadline.addingTimeInterval(TimeInterval(session.steps[completedIndex + 1].durationSeconds))
            }
        }
    }

    func cancelNotifications() {
        center.removePendingNotificationRequests(withIdentifiers: (0..<5).map { "panenka.timer.step.\($0)" })
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list])
    }
}
