import AVFoundation
import Foundation
import Observation

/// Offline native macOS German TTS service backed by AVSpeechSynthesizer.
/// Automatically prefers the highest-quality local `de-DE` voice (e.g., Anna).
@MainActor
@Observable
public final class SpeechService: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    public private(set) var isSpeaking: Bool = false
    public private(set) var activeText: String = ""
    public private(set) var activeVoiceName: String = "de-DE"

    public override init() {
        super.init()
        synthesizer.delegate = self
        if let voice = Self.resolveBestGermanVoice() {
            activeVoiceName = "\(voice.name) (\(voice.language))"
        }
    }

    public func speak(_ text: String, slow: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = Self.resolveBestGermanVoice() ?? AVSpeechSynthesisVoice(language: "de-DE")
        utterance.rate = slow ? 0.35 : 0.48
        utterance.pitchMultiplier = 1.0
        utterance.preUtteranceDelay = 0.02

        activeText = trimmed
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    public func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        activeText = ""
    }

    public static func resolveBestGermanVoice() -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased().hasPrefix("de")
        }
        // Prefer de-DE enhanced/premium voices, then Anna, then any de-DE voice
        if let premium = voices.first(where: { $0.language == "de-DE" && $0.quality == .premium }) {
            return premium
        }
        if let enhanced = voices.first(where: { $0.language == "de-DE" && $0.quality == .enhanced }) {
            return enhanced
        }
        if let anna = voices.first(where: { $0.language == "de-DE" && $0.name.localizedCaseInsensitiveContains("Anna") }) {
            return anna
        }
        return voices.first(where: { $0.language == "de-DE" }) ?? voices.first
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.activeText = ""
        }
    }

    nonisolated public func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.isSpeaking = false
            self.activeText = ""
        }
    }
}
