//
//  OnboardingView.swift
//  StoryBuddy
//
//  First-time user onboarding
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isPresented: Bool
    @State private var currentPage = 0

    let pages = [
        OnboardingPage(
            emoji: "✨",
            title: "Welcome to StoryBuddy!",
            description: "Create your own amazing stories with the help of your Creative Companion.",
            buttonText: "Next"
        ),
        OnboardingPage(
            emoji: "🎤",
            title: "Speak Your Story",
            description: "Use your voice to answer questions and bring your characters to life. Or type if you prefer!",
            buttonText: "Next"
        ),
        OnboardingPage(
            emoji: "🎨",
            title: "Draw Your World",
            description: "Bring your story to life with drawings. You can draw or just describe what you imagine!",
            buttonText: "Next"
        ),
        OnboardingPage(
            emoji: "📖",
            title: "Your Complete Story",
            description: "When you're done, you'll have a real story you can read, share, and keep forever!",
            buttonText: "Start Creating"
        )
    ]

    var body: some View {
        VStack(spacing: 40) {
            Spacer()

            // Page content
            VStack(spacing: 24) {
                Text(pages[currentPage].emoji)
                    .font(.system(size: 80))

                Text(pages[currentPage].title)
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)

                Text(pages[currentPage].description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer()

            // Page indicators
            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.blue : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }

            // Action button
            Button(action: handleButtonTap) {
                Text(pages[currentPage].buttonText)
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(15)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(Color.white)
    }

    private func handleButtonTap() {
        if currentPage < pages.count - 1 {
            withAnimation {
                currentPage += 1
            }
        } else {
            isPresented = false
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let emoji: String
    let title: String
    let description: String
    let buttonText: String
}

// MARK: - Preview
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(isPresented: .constant(true))
    }
}
