//
//  VoiceInputButton.swift
//  StoryBuddy
//
//  Tap-to-speak voice input button
//

import SwiftUI

struct VoiceInputButtonView: View {
    @Binding var isRecording: Bool
    var onStart: () -> Void
    var onStop: () -> Void

    @State private var pulseAnimation = false

    var body: some View {
        Button(action: toggleRecording) {
            ZStack {
                // Pulsing circle when recording
                if isRecording {
                    Circle()
                        .fill(Color.red.opacity(0.3))
                        .frame(width: 100, height: 100)
                        .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 1.0)
                                .repeatForever(autoreverses: true),
                            value: pulseAnimation
                        )
                }

                // Main button
                Circle()
                    .fill(isRecording ? Color.red : Color.blue)
                    .frame(width: 80, height: 80)
                    .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)

                // Microphone icon
                Image(systemName: isRecording ? "mic.fill" : "mic")
                    .font(.system(size: 32))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(PlainButtonStyle())
        .onChange(of: isRecording) { newValue in
            if newValue {
                pulseAnimation = true
            }
        }

        // Recording indicator text
        if isRecording {
            Text("Listening...")
                .font(.subheadline)
                .foregroundColor(.red)
                .padding(.top, 4)
        } else {
            Text("Tap to speak")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.top, 4)
        }
    }

    private func toggleRecording() {
        if isRecording {
            onStop()
        } else {
            onStart()
        }
    }
}

// MARK: - Preview
struct VoiceInputButtonView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            VoiceInputButtonView(
                isRecording: .constant(false),
                onStart: {},
                onStop: {}
            )

            VoiceInputButtonView(
                isRecording: .constant(true),
                onStart: {},
                onStop: {}
            )
        }
    }
}
