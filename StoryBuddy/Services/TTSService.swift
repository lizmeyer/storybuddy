//
//  TTSService.swift
//  StoryBuddy
//
//  Text-to-speech service using AVSpeechSynthesizer
//

import Foundation
import AVFoundation

class TTSService: NSObject, ObservableObject {
    @Published var isSpeaking = false
    @Published var currentText: String?

    private let synthesizer = AVSpeechSynthesizer()
    private var audioSession: AVAudioSession = .sharedInstance()

    override init() {
        super.init()
        synthesizer.delegate = self
        configureAudioSession()
    }

    // MARK: - Configuration
    private func configureAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [])
            try audioSession.setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }

    // MARK: - Speech Methods
    func speak(_ text: String, rate: Float = 0.5, voice: AVSpeechSynthesisVoice? = nil) {
        // Stop any current speech
        if isSpeaking {
            stop()
        }

        currentText = text

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate  // 0.5 is slightly slower, good for kids
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0

        // Use a friendly voice (default to English US)
        if let selectedVoice = voice {
            utterance.voice = selectedVoice
        } else {
            utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        }

        synthesizer.speak(utterance)
        isSpeaking = true
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .immediate)
    }

    func resume() {
        synthesizer.continueSpeaking()
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        currentText = nil
    }

    // MARK: - Voice Selection
    static func getAvailableVoices(language: String = "en-US") -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices().filter { voice in
            voice.language.starts(with: language)
        }
    }

    static func getDefaultVoice() -> AVSpeechSynthesisVoice? {
        // Try to get a high-quality, friendly voice
        let voices = getAvailableVoices()
        // Prefer enhanced quality voices
        if let enhancedVoice = voices.first(where: { $0.quality == .enhanced }) {
            return enhancedVoice
        }
        return voices.first
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension TTSService: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = true
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.currentText = nil
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
            self.currentText = nil
        }
    }
}

// MARK: - Pre-configured Questions for Creative Companion Voice
extension TTSService {
    /// Speak with the Creative Companion persona: warm, supportive, like a curious older sibling
    func speakAsCompanion(_ text: String) {
        // Use slightly slower rate for kids to follow along
        speak(text, rate: 0.48, voice: TTSService.getDefaultVoice())
    }

    /// Speak celebration messages with more energy
    func speakCelebration(_ text: String) {
        speak(text, rate: 0.55, voice: TTSService.getDefaultVoice())
    }
}
