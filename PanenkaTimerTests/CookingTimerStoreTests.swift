import XCTest
@testable import PanenkaTimer

@MainActor
final class CookingTimerStoreTests: XCTestCase {
    func testSixHundredGramMediumPlanKeepsBaseTimes() {
        let steps = CookingPlan.steps(weightGrams: 600, doneness: .medium)
        XCTAssertEqual(steps.map(\.durationSeconds), [240, 240, 120, 120, 480])
        XCTAssertEqual(steps.map(\.title), ["První strana", "Druhá strana", "První bok", "Druhý bok", "Odpočinek"])
    }

    func testWeightAndDonenessRecalculateTheCookingSteps() {
        let lightPink = CookingPlan.steps(weightGrams: 300, doneness: .pink)
        let heavyWellDone = CookingPlan.steps(weightGrams: 1000, doneness: .wellDone)

        XCTAssertLessThan(lightPink[0].durationSeconds, 240)
        XCTAssertGreaterThan(heavyWellDone[0].durationSeconds, 240)
        XCTAssertEqual(lightPink[4].durationSeconds, 480)
        XCTAssertEqual(heavyWellDone[4].durationSeconds, 480)
        XCTAssertTrue(lightPink.allSatisfy { $0.durationSeconds >= 60 })
    }

    func testPauseResumeAndElapsedDeadlineMoveToTheNextStep() {
        let harness = makeHarness()
        harness.store.start(weightGrams: 600, doneness: .medium)
        harness.clock.advance(180)
        harness.store.refresh()
        XCTAssertEqual(harness.store.remainingSeconds, 60)

        harness.store.pause()
        harness.clock.advance(300)
        harness.store.refresh()
        XCTAssertEqual(harness.store.session?.currentStepIndex, 0)
        XCTAssertEqual(harness.store.remainingSeconds, 60)

        harness.store.resume()
        harness.clock.advance(59)
        harness.store.refresh()
        XCTAssertEqual(harness.store.session?.currentStepIndex, 0)
        harness.clock.advance(1)
        harness.store.refresh()
        XCTAssertEqual(harness.store.session?.currentStepIndex, 1)
        XCTAssertEqual(harness.store.remainingSeconds, 240)
        XCTAssertGreaterThanOrEqual(harness.notifications.scheduleCount, 2)
        XCTAssertGreaterThanOrEqual(harness.notifications.cancelCount, 1)
    }

    func testAddMinuteSkipAndGoBackControlsUpdateTheCurrentStep() {
        let harness = makeHarness()
        harness.store.start(weightGrams: 600, doneness: .medium)
        harness.store.addMinute()
        XCTAssertEqual(harness.store.remainingSeconds, 300)

        harness.store.skipCurrentStep()
        XCTAssertEqual(harness.store.session?.currentStepIndex, 1)
        XCTAssertEqual(harness.store.remainingSeconds, 240)

        harness.store.goBackOneStep()
        XCTAssertEqual(harness.store.session?.currentStepIndex, 0)
        XCTAssertEqual(harness.store.remainingSeconds, 240)
    }

    func testRunningSessionRecoversFromPersistedDeadlineAfterBackgroundTime() {
        let harness = makeHarness()
        harness.store.start(weightGrams: 600, doneness: .medium)
        harness.clock.advance(250)

        let restored = CookingTimerStore(
            defaults: harness.defaults,
            notifications: harness.notifications,
            clock: { harness.clock.date }
        )

        XCTAssertEqual(restored.session?.currentStepIndex, 1)
        XCTAssertEqual(restored.remainingSeconds, 230)
        XCTAssertTrue(restored.session?.isRunning == true)
    }

    func testCompletedCookIsSavedAndRestoredInLocalHistory() {
        let harness = makeHarness()
        harness.store.start(weightGrams: 750, doneness: .wellDone)
        for _ in 0..<5 { harness.store.skipCurrentStep() }

        XCTAssertTrue(harness.store.session?.isCompleted == true)
        XCTAssertEqual(harness.store.history.count, 1)
        XCTAssertEqual(harness.store.history.first?.weightGrams, 750)
        XCTAssertEqual(harness.store.history.first?.doneness, .wellDone)

        let restored = CookingTimerStore(
            defaults: harness.defaults,
            notifications: harness.notifications,
            clock: { harness.clock.date }
        )
        XCTAssertEqual(restored.history, harness.store.history)
        XCTAssertTrue(restored.session?.isCompleted == true)
    }

    func testResetClearsTheSavedSessionAndCancelsNotifications() {
        let harness = makeHarness()
        harness.store.start(weightGrams: 600, doneness: .medium)
        harness.store.reset()

        XCTAssertNil(harness.store.session)
        XCTAssertGreaterThanOrEqual(harness.notifications.cancelCount, 1)
        let restored = CookingTimerStore(
            defaults: harness.defaults,
            notifications: harness.notifications,
            clock: { harness.clock.date }
        )
        XCTAssertNil(restored.session)
    }

    func testExistingTimerFromThePreviousAppVersionIsMigrated() {
        let harness = makeHarness()
        harness.defaults.set(harness.clock.date.addingTimeInterval(-120), forKey: "startedAt")

        let restored = CookingTimerStore(
            defaults: harness.defaults,
            notifications: harness.notifications,
            clock: { harness.clock.date }
        )

        XCTAssertEqual(restored.session?.weightGrams, 600)
        XCTAssertEqual(restored.session?.currentStepIndex, 0)
        XCTAssertEqual(restored.remainingSeconds, 120)
        XCTAssertNotNil(harness.defaults.data(forKey: "panenka.timer.session.v2"))
        XCTAssertNil(harness.defaults.object(forKey: "startedAt"))
    }

    private func makeHarness() -> Harness {
        let suiteName = "PanenkaTimerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let clock = MutableClock()
        let notifications = FakeNotifications()
        let store = CookingTimerStore(defaults: defaults, notifications: notifications, clock: { clock.date })
        return Harness(store: store, defaults: defaults, clock: clock, notifications: notifications)
    }
}

@MainActor
private final class MutableClock {
    var date = Date(timeIntervalSince1970: 1_800_000_000)
    func advance(_ seconds: TimeInterval) { date = date.addingTimeInterval(seconds) }
}

private final class FakeNotifications: CookingNotificationScheduling {
    private(set) var requestCount = 0
    private(set) var scheduleCount = 0
    private(set) var cancelCount = 0

    func requestAuthorization() { requestCount += 1 }
    func scheduleNotifications(for session: CookingSession, from now: Date) { scheduleCount += 1 }
    func cancelNotifications() { cancelCount += 1 }
}

@MainActor
private struct Harness {
    let store: CookingTimerStore
    let defaults: UserDefaults
    let clock: MutableClock
    let notifications: FakeNotifications
}
