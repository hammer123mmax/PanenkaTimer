import AVFoundation
import AudioToolbox
import UIKit

@MainActor
enum CookingFeedback {
    private static let synthesizer = AVSpeechSynthesizer()

    static func stepChanged(title: String, isFirstStep: Bool) {
        guard UIApplication.shared.applicationState == .active else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(isFirstStep ? .success : .warning)
        AudioServicesPlaySystemSound(1007)
        if UserDefaults.standard.bool(forKey: "panenka.voiceAnnouncements") {
            let utterance = AVSpeechUtterance(string: isFirstStep ? "Začínáme. \(title)." : "Pozor, další krok. \(title).")
            utterance.voice = AVSpeechSynthesisVoice(language: "cs-CZ")
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
            synthesizer.speak(utterance)
        }
    }

    static func buttonTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    static func finished() {
        guard UIApplication.shared.applicationState == .active else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        if UserDefaults.standard.bool(forKey: "panenka.voiceAnnouncements") {
            let utterance = AVSpeechUtterance(string: "Hotovo, Maxi. Dobrou chuť.")
            utterance.voice = AVSpeechSynthesisVoice(language: "cs-CZ")
            synthesizer.speak(utterance)
        }
    }
}
