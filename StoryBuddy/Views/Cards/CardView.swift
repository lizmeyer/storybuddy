//
//  CardView.swift
//  StoryBuddy
//
//  Individual card view with question and input methods
//

import SwiftUI

struct CardView: View {
    let card: Card
    let sectionType: SectionType
    @Binding var response: String
    @StateObject var voiceService = VoiceService()
    @StateObject var ttsService = TTSService()

    @State private var isShowingDrawing = false
    @State private var isListening = false
    @State private var showTypingInput = false

    var onComplete: (Response) -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Section indicator
            HStack {
                Text("\(sectionType.emoji) \(sectionType.rawValue)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                Text("Card \(card.order)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)

            // Question card
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)

                VStack(spacing: 20) {
                    // Play question button
                    HStack {
                        Spacer()
                        Button(action: playQuestion) {
                            Image(systemName: ttsService.isSpeaking ? "speaker.wave.3.fill" : "speaker.wave.2")
                                .foregroundColor(.blue)
                        }
                    }

                    // Question text
                    Text(card.question)
                        .font(.title3)
                        .fontWeight(.medium)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.primary)
                        .padding()

                    Divider()

                    // Input methods
                    if card.type == .drawing {
                        drawingInputSection
                    } else {
                        textInputSection
                    }
                }
                .padding()
            }
            .padding(.horizontal)

            Spacer()
        }
        .onAppear {
            // Auto-play question when card appears
            playQuestion()
        }
    }

    // MARK: - Text Input Section
    private var textInputSection: some View {
        VStack(spacing: 16) {
            // Voice input button
            VoiceInputButtonView(
                isRecording: $isListening,
                onStart: startVoiceInput,
                onStop: stopVoiceInput
            )

            // Show transcribed text
            if !response.isEmpty {
                Text(response)
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(10)
            }

            // Type instead option
            Button(action: { showTypingInput.toggle() }) {
                HStack {
                    Image(systemName: "keyboard")
                    Text(showTypingInput ? "Hide Keyboard" : "Type Instead")
                }
                .font(.subheadline)
                .foregroundColor(.blue)
            }

            if showTypingInput {
                TextField("Type your answer...", text: $response)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
            }

            // Continue button
            if !response.isEmpty {
                Button(action: submitResponse) {
                    HStack {
                        Text("Continue")
                        Image(systemName: "arrow.right")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(15)
                }
                .padding(.top)
            }
        }
    }

    // MARK: - Drawing Input Section
    private var drawingInputSection: some View {
        VStack(spacing: 16) {
            Button(action: { isShowingDrawing = true }) {
                HStack {
                    Image(systemName: "pencil.tip.crop.circle")
                    Text("Start Drawing")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.purple)
                .cornerRadius(15)
            }

            if card.allowDescribeInstead {
                Text("or")
                    .foregroundColor(.secondary)

                Button(action: { showTypingInput = true }) {
                    HStack {
                        Image(systemName: "bubble.left.and.bubble.right")
                        Text("Describe It Instead")
                    }
                    .font(.subheadline)
                    .foregroundColor(.blue)
                }

                if showTypingInput {
                    VStack(spacing: 12) {
                        VoiceInputButtonView(
                            isRecording: $isListening,
                            onStart: startVoiceInput,
                            onStop: stopVoiceInput
                        )

                        if !response.isEmpty {
                            Text(response)
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(10)

                            Button(action: submitResponse) {
                                Text("Generate Image")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .frame(maxWidth: .infinity)
                                    .background(Color.green)
                                    .cornerRadius(15)
                            }
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $isShowingDrawing) {
            DrawingCanvasView(
                prompt: card.drawingPrompt ?? "Draw here",
                onComplete: handleDrawingComplete
            )
        }
    }

    // MARK: - Actions
    private func playQuestion() {
        ttsService.speakAsCompanion(card.question)
    }

    private func startVoiceInput() {
        if voiceService.canRecord {
            voiceService.startRecording()
            isListening = true
        } else {
            // Request authorization
            voiceService.requestAuthorization { authorized in
                if authorized {
                    voiceService.startRecording()
                    isListening = true
                }
            }
        }
    }

    private func stopVoiceInput() {
        voiceService.stopRecording()
        response = voiceService.transcribedText
        isListening = false
    }

    private func submitResponse() {
        let newResponse = Response(
            cardId: card.id,
            inputMethod: isListening ? "voice" : "typing",
            textContent: response,
            isComplete: true,
            voiceTranscript: isListening ? response : nil
        )

        onComplete(newResponse)
    }

    private func handleDrawingComplete(image: UIImage, enhanced: UIImage?, version: DrawingVersion) {
        let newResponse = Response(
            cardId: card.id,
            inputMethod: "drawing",
            isComplete: true
        )

        onComplete(newResponse)
    }
}

// MARK: - Preview
struct CardView_Previews: PreviewProvider {
    static var previews: some View {
        CardView(
            card: Card(
                sectionId: UUID(),
                order: 1,
                question: "What's your character's name?",
                type: .text
            ),
            sectionType: .character,
            response: .constant(""),
            onComplete: { _ in }
        )
    }
}
