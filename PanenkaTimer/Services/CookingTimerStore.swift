import Foundation
import SwiftUI
import UIKit

protocol CookingNotificationScheduling: AnyObject {
    func requestAuthorization()
    func scheduleNotifications(for session: CookingSession, from now: Date)
    func cancelNotifications()
}

@MainActor
final class CookingTimerStore: ObservableObject {
    @Published private(set) var session: CookingSession?
    @Published private(set) var history: [CookRecord]
    @Published private(set) var now: Date

    private let defaults: UserDefaults
    private let notifications: CookingNotificationScheduling
    private let clock: () -> Date
    private let sessionKey = "panenka.timer.session.v2"
    private let historyKey = "panenka.timer.history.v2"

    init(
        defaults: UserDefaults = .standard,
        notifications: CookingNotificationScheduling = NotificationService.shared,
        clock: @escaping () -> Date = Date.init
    ) {
        self.defaults = defaults
        self.notifications = notifications
        self.clock = clock
        self.now = clock()
        var migratedLegacyTimer = false
        if let saved = Self.decode(CookingSession.self, key: "panenka.timer.session.v2", from: defaults) {
            self.session = saved
        } else if let legacyStart = defaults.object(forKey: "startedAt") as? Date {
            self.session = CookingSession(weightGrams: 600, doneness: .medium, startedAt: legacyStart)
            migratedLegacyTimer = true
        } else {
            self.session = nil
        }
        self.history = Self.decode([CookRecord].self, key: "panenka.timer.history.v2", from: defaults) ?? []
        if migratedLegacyTimer {
            persistSession()
            defaults.removeObject(forKey: "startedAt")
        }
        refresh()
    }

    var isCooking: Bool { session.map { !$0.isCompleted } ?? false }
    var remainingSeconds: Int { session?.secondsRemaining(at: now) ?? 0 }
    var currentStep: CookingStep? { session?.currentStep }
    var nextStep: CookingStep? {
        guard let session else { return nil }
        let nextIndex = session.currentStepIndex + 1
        guard nextIndex < session.steps.count else { return nil }
        return session.steps[nextIndex]
    }

    func start(weightGrams: Int, doneness: Doneness) {
        let start = clock()
        now = start
        defaults.removeObject(forKey: "startedAt")
        notifications.requestAuthorization()
        session = CookingSession(weightGrams: weightGrams, doneness: doneness, startedAt: start)
        persistSession()
        scheduleNotifications()
        CookingFeedback.stepChanged(title: session?.currentStep?.title ?? "", isFirstStep: true)
    }

    func refresh() {
        let currentTime = clock()
        now = currentTime
        guard var updated = session, updated.isRunning else { return }

        var changed = false
        var lastTransition: String?
        while let deadline = updated.stepEndsAt, deadline <= currentTime, updated.isRunning {
            let nextIndex = updated.currentStepIndex + 1
            if nextIndex >= updated.steps.count {
                updated.currentStepIndex = updated.steps.count
                updated.remainingSeconds = 0
                updated.stepEndsAt = nil
                updated.isRunning = false
                updated.completedAt = deadline
                session = updated
                finish(updated, at: deadline)
                return
            }

            updated.currentStepIndex = nextIndex
            updated.remainingSeconds = updated.steps[nextIndex].durationSeconds
            updated.stepEndsAt = deadline.addingTimeInterval(TimeInterval(updated.remainingSeconds))
            changed = true
            lastTransition = updated.steps[nextIndex].title
        }

        if changed {
            session = updated
            persistSession()
            scheduleNotifications()
            if let lastTransition {
                CookingFeedback.stepChanged(title: lastTransition, isFirstStep: false)
            }
        }
    }

    func pause() {
        refresh()
        guard var updated = session, updated.isRunning else { return }
        updated.remainingSeconds = updated.secondsRemaining(at: now)
        updated.isRunning = false
        updated.stepEndsAt = nil
        session = updated
        notifications.cancelNotifications()
        persistSession()
    }

    func resume() {
        guard var updated = session, !updated.isCompleted, !updated.isRunning,
              updated.currentStepIndex < updated.steps.count else { return }
        let currentTime = clock()
        now = currentTime
        updated.stepEndsAt = currentTime.addingTimeInterval(TimeInterval(max(1, updated.remainingSeconds)))
        updated.isRunning = true
        session = updated
        persistSession()
        scheduleNotifications()
    }

    func addMinute() {
        refresh()
        guard var updated = session, !updated.isCompleted else { return }
        if updated.isRunning, let deadline = updated.stepEndsAt {
            updated.stepEndsAt = deadline.addingTimeInterval(60)
        } else {
            updated.remainingSeconds += 60
        }
        session = updated
        persistSession()
        scheduleNotifications()
        CookingFeedback.buttonTap()
    }

    func skipCurrentStep() {
        refresh()
        guard var updated = session, !updated.isCompleted else { return }
        let currentTime = clock()
        if updated.currentStepIndex + 1 >= updated.steps.count {
            updated.currentStepIndex = updated.steps.count
            updated.remainingSeconds = 0
            updated.stepEndsAt = nil
            updated.isRunning = false
            updated.completedAt = currentTime
            session = updated
            finish(updated, at: currentTime)
            return
        }

        updated.currentStepIndex += 1
        let duration = updated.steps[updated.currentStepIndex].durationSeconds
        updated.remainingSeconds = duration
        updated.stepEndsAt = updated.isRunning ? currentTime.addingTimeInterval(TimeInterval(duration)) : nil
        session = updated
        persistSession()
        scheduleNotifications()
        CookingFeedback.stepChanged(title: updated.steps[updated.currentStepIndex].title, isFirstStep: false)
    }

    func goBackOneStep() {
        refresh()
        guard var updated = session, !updated.isCompleted else { return }
        let currentTime = clock()
        let targetIndex = max(0, updated.currentStepIndex - 1)
        updated.currentStepIndex = targetIndex
        let duration = updated.steps[targetIndex].durationSeconds
        updated.remainingSeconds = duration
        updated.stepEndsAt = updated.isRunning ? currentTime.addingTimeInterval(TimeInterval(duration)) : nil
        now = currentTime
        session = updated
        persistSession()
        scheduleNotifications()
        CookingFeedback.stepChanged(title: updated.steps[targetIndex].title, isFirstStep: targetIndex == 0)
    }

    func reset() {
        session = nil
        defaults.removeObject(forKey: sessionKey)
        defaults.removeObject(forKey: "startedAt")
        notifications.cancelNotifications()
    }

    private func finish(_ completed: CookingSession, at date: Date) {
        history.insert(CookRecord(session: completed, finishedAt: date), at: 0)
        history = Array(history.prefix(20))
        persistHistory()
        persistSession()
        defaults.removeObject(forKey: "startedAt")
        notifications.cancelNotifications()
        CookingFeedback.finished()
    }

    private func scheduleNotifications() {
        guard let session, session.isRunning else {
            notifications.cancelNotifications()
            return
        }
        notifications.scheduleNotifications(for: session, from: clock())
    }

    private func persistSession() {
        guard let session, let data = try? JSONEncoder().encode(session) else {
            defaults.removeObject(forKey: sessionKey)
            return
        }
        defaults.set(data, forKey: sessionKey)
    }

    private func persistHistory() {
        guard let data = try? JSONEncoder().encode(history) else { return }
        defaults.set(data, forKey: historyKey)
    }

    private static func decode<T: Decodable>(_ type: T.Type, key: String, from defaults: UserDefaults) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}
