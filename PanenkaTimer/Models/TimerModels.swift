import Foundation

enum Doneness: String, CaseIterable, Identifiable, Codable {
    case pink
    case medium
    case wellDone

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pink: "Růžová"
        case .medium: "Střední"
        case .wellDone: "Propečená"
        }
    }

    var subtitle: String {
        switch self {
        case .pink: "šťavnatá"
        case .medium: "vyvážená"
        case .wellDone: "důkladná"
        }
    }

    var targetTemperature: String {
        switch self {
        case .pink: "63–65 °C"
        case .medium: "66–68 °C"
        case .wellDone: "71–74 °C"
        }
    }

    var cookingMultiplier: Double {
        switch self {
        case .pink: 0.85
        case .medium: 1.0
        case .wellDone: 1.2
        }
    }
}

struct CookingStep: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let instruction: String
    let baseSeconds: Int
    let durationSeconds: Int
    let isRest: Bool
}

enum CookingPlan {
    static func steps(weightGrams: Int, doneness: Doneness) -> [CookingStep] {
        let weightFactor = sqrt(Double(weightGrams) / 600.0)
        let base: [(String, String, Int, Bool)] = [
            ("První strana", "Polož suché maso do horké pánve s lesklým olejem. Nech ho opékat bez posouvání.", 240, false),
            ("Druhá strana", "Otoč kleštěmi, až se maso dobře uvolňuje. Nepřitlačuj ho obracečkou.", 240, false),
            ("První bok", "Otoč na první bok. Cílem je zlatohnědá kůrka po celé délce.", 120, false),
            ("Druhý bok", "Stáhni výkon. Přidej máslo, rozmáčknutý česnek a tymián; lžící přelévej maso.", 120, false),
            ("Odpočinek", "Přesuň maso na prkénko a volně ho přikryj alobalem.", 480, true)
        ]

        return base.enumerated().map { index, step in
            let seconds: Int
            if step.3 {
                seconds = step.2
            } else {
                let rawMinutes = Double(step.2) / 60.0 * weightFactor * doneness.cookingMultiplier
                seconds = max(60, Int(rawMinutes.rounded()) * 60)
            }
            return CookingStep(
                id: index,
                title: step.0,
                instruction: step.1,
                baseSeconds: step.2,
                durationSeconds: seconds,
                isRest: step.3
            )
        }
    }
}

struct CookingSession: Identifiable, Codable, Equatable {
    let id: UUID
    let startedAt: Date
    let weightGrams: Int
    let doneness: Doneness
    let steps: [CookingStep]
    var currentStepIndex: Int
    var remainingSeconds: Int
    var stepEndsAt: Date?
    var isRunning: Bool
    var completedAt: Date?

    init(weightGrams: Int, doneness: Doneness, startedAt: Date) {
        self.id = UUID()
        self.startedAt = startedAt
        self.weightGrams = weightGrams
        self.doneness = doneness
        self.steps = CookingPlan.steps(weightGrams: weightGrams, doneness: doneness)
        self.currentStepIndex = 0
        self.remainingSeconds = self.steps.first?.durationSeconds ?? 0
        self.stepEndsAt = startedAt.addingTimeInterval(TimeInterval(self.remainingSeconds))
        self.isRunning = true
        self.completedAt = nil
    }

    var isCompleted: Bool { completedAt != nil }
    var currentStep: CookingStep? {
        guard currentStepIndex >= 0, currentStepIndex < steps.count else { return nil }
        return steps[currentStepIndex]
    }
    var plannedSeconds: Int { steps.reduce(0) { $0 + $1.durationSeconds } }

    func secondsRemaining(at date: Date) -> Int {
        guard isRunning, let stepEndsAt else { return max(0, remainingSeconds) }
        return max(0, Int(ceil(stepEndsAt.timeIntervalSince(date))))
    }

    func stepProgress(at date: Date) -> Double {
        guard let currentStep, currentStep.durationSeconds > 0 else { return 1 }
        let left = Double(secondsRemaining(at: date))
        return min(1, max(0, 1 - left / Double(currentStep.durationSeconds)))
    }
}

struct CookRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let finishedAt: Date
    let weightGrams: Int
    let doneness: Doneness
    let plannedSeconds: Int

    init(session: CookingSession, finishedAt: Date) {
        self.id = session.id
        self.finishedAt = finishedAt
        self.weightGrams = session.weightGrams
        self.doneness = session.doneness
        self.plannedSeconds = session.plannedSeconds
    }
}

extension Int {
    var clockString: String {
        let minutes = self / 60
        let seconds = self % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var minutesString: String {
        let roundedMinutes = Int((Double(self) / 60.0).rounded())
        return "\(roundedMinutes) min"
    }
}
