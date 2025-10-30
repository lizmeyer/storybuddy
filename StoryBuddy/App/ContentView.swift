//
//  ContentView.swift
//  StoryBuddy
//
//  Main content view - routes to appropriate screens
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: StoryViewModel
    @State private var showOnboarding = false
    @State private var currentResponse = ""

    var body: some View {
        NavigationView {
            ZStack {
                if let story = viewModel.currentStory {
                    if story.isComplete {
                        // Show completed story
                        StoryViewerView(story: story)
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    Button("New Story") {
                                        viewModel.startNewStory()
                                    }
                                }
                            }
                    } else {
                        // Show current card
                        mainStoryView
                    }
                } else {
                    // Loading or error state
                    ProgressView("Loading...")
                }

                // Celebration overlay
                if viewModel.showCelebration {
                    CelebrationView()
                        .transition(.scale)
                }
            }
            .navigationTitle("StoryBuddy")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showOnboarding) {
            OnboardingView(isPresented: $showOnboarding)
        }
        .onAppear {
            // Show onboarding for first launch
            if !UserDefaults.standard.bool(forKey: "hasSeenOnboarding") {
                showOnboarding = true
                UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
            }
        }
    }

    // MARK: - Main Story View
    private var mainStoryView: some View {
        VStack(spacing: 0) {
            // Progress bar
            ProgressBarView(progress: viewModel.getProgressPercentage())

            // Progress text
            Text(viewModel.getProgressText())
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.vertical, 8)

            // Current card
            if let card = viewModel.currentCard,
               let section = viewModel.currentSection {
                CardView(
                    card: card,
                    sectionType: section.type,
                    response: $currentResponse,
                    onComplete: handleCardCompletion
                )
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .leading)
                ))
            } else {
                Text("No card available")
                    .foregroundColor(.secondary)
            }

            // Navigation controls
            navigationControls
        }
    }

    // MARK: - Navigation Controls
    private var navigationControls: some View {
        HStack(spacing: 20) {
            Button(action: { viewModel.moveToPreviousCard() }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(viewModel.canGoBack() ? .blue : .gray)
            }
            .disabled(!viewModel.canGoBack())

            Spacer()

            Text(viewModel.getSectionProgress())
                .font(.caption)
                .foregroundColor(.secondary)

            Spacer()

            Button(action: { viewModel.moveToNextCard() }) {
                Image(systemName: "chevron.right")
                    .font(.title2)
                    .foregroundColor(viewModel.canGoForward() ? .blue : .gray)
            }
            .disabled(!viewModel.canGoForward())
        }
        .padding()
        .background(Color.white)
        .shadow(color: .black.opacity(0.1), radius: 5, y: -2)
    }

    // MARK: - Actions
    private func handleCardCompletion(_ response: Response) {
        viewModel.saveResponse(response)
        currentResponse = ""
    }
}

// MARK: - Progress Bar View
struct ProgressBarView: View {
    let progress: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))

                Rectangle()
                    .fill(Color.blue)
                    .frame(width: geometry.size.width * CGFloat(progress))
            }
        }
        .frame(height: 6)
    }
}

// MARK: - Celebration View
struct CelebrationView: View {
    @State private var scale: CGFloat = 0.5

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                Text("🎉")
                    .font(.system(size: 100))
                    .scaleEffect(scale)

                Text("Great Job!")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("Section Complete!")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            .padding(40)
            .background(Color.blue.opacity(0.9))
            .cornerRadius(20)
            .shadow(radius: 20)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6)) {
                scale = 1.0
            }
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(StoryViewModel())
    }
}
