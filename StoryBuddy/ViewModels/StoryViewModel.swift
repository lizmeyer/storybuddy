//
//  StoryViewModel.swift
//  StoryBuddy
//
//  Main view model managing story state and coordination
//

import Foundation
import SwiftUI
import Combine

@MainActor
class StoryViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var currentStory: Story?
    @Published var currentSection: Section?
    @Published var currentCard: Card?
    @Published var currentCardIndex: Int = 0
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showCelebration: Bool = false

    // MARK: - Services
    private let dataManager = CoreDataManager.shared
    private var aiService: AIService?
    private var imageService: ImageGenerationService?

    // MARK: - Initialization
    init() {
        loadOrCreateStory()
    }

    func configure(openAIKey: String, imageAPIKey: String, imageProvider: ImageProvider = .dalle) {
        self.aiService = AIService(apiKey: openAIKey)
        self.imageService = ImageGenerationService(provider: imageProvider, apiKey: imageAPIKey)
    }

    // MARK: - Story Management
    func loadOrCreateStory() {
        if let existingStory = dataManager.loadStory() {
            currentStory = existingStory
            currentSection = existingStory.currentSection
            currentCard = currentSection?.nextIncompleteCard
            currentCardIndex = currentSection?.currentCardIndex ?? 0
        } else {
            startNewStory()
        }
    }

    func startNewStory() {
        currentStory = Story.createNew()
        currentSection = currentStory?.sections.first
        currentCard = currentSection?.cards.first
        currentCardIndex = 0
        saveStory()
    }

    func saveStory() {
        guard let story = currentStory else { return }
        dataManager.saveStory(story)
    }

    func deleteCurrentStory() {
        guard let story = currentStory else { return }
        dataManager.deleteStory(story)
        startNewStory()
    }

    // MARK: - Navigation
    func moveToNextCard() {
        guard let section = currentSection else { return }

        currentCardIndex += 1

        if currentCardIndex < section.cards.count {
            currentCard = section.cards[currentCardIndex]
        } else {
            // Section complete!
            markSectionComplete()
        }
    }

    func moveToPreviousCard() {
        guard currentCardIndex > 0 else { return }
        currentCardIndex -= 1
        currentCard = currentSection?.cards[currentCardIndex]
    }

    func canGoBack() -> Bool {
        return currentCardIndex > 0
    }

    func canGoForward() -> Bool {
        guard let section = currentSection,
              let card = currentCard,
              let response = section.responses[card.id] else {
            return false
        }
        return response.isComplete
    }

    // MARK: - Response Management
    func saveResponse(_ response: Response) {
        guard var section = currentSection,
              var story = currentStory,
              let card = currentCard else { return }

        section.addResponse(response, for: card.id)
        story.updateSection(section)

        currentStory = story
        currentSection = section

        saveStory()

        // Move to next card
        if response.isComplete {
            moveToNextCard()
        }
    }

    func saveTextResponse(_ text: String, inputMethod: String) {
        guard let card = currentCard else { return }

        let response = Response(
            cardId: card.id,
            inputMethod: inputMethod,
            textContent: text,
            isComplete: !text.isEmpty
        )

        saveResponse(response)
    }

    func saveDrawingResponse(_ image: UIImage, enhanced: UIImage? = nil, selectedVersion: DrawingVersion = .original) {
        guard let card = currentCard else { return }

        // Save images to disk
        let originalPath = dataManager.saveImage(image, withId: card.id)
        var enhancedPath: String? = nil

        if let enhancedImage = enhanced {
            let enhancedId = UUID()
            enhancedPath = dataManager.saveImage(enhancedImage, withId: enhancedId)
        }

        let response = Response(
            cardId: card.id,
            inputMethod: "drawing",
            drawingImagePath: originalPath,
            enhancedImagePath: enhancedPath,
            selectedVersion: selectedVersion,
            isComplete: true
        )

        saveResponse(response)
    }

    // MARK: - Section Management
    private func markSectionComplete() {
        guard var section = currentSection,
              var story = currentStory else { return }

        section.isComplete = true
        section.completedAt = Date()
        story.updateSection(section)

        currentStory = story
        saveStory()

        // Show celebration
        showCelebration = true

        // Move to next section after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.showCelebration = false
            self?.moveToNextSection()
        }
    }

    private func moveToNextSection() {
        guard let story = currentStory else { return }

        if let nextSection = story.nextSection {
            currentSection = nextSection
            currentCard = nextSection.cards.first
            currentCardIndex = 0
        } else {
            // Story complete!
            markStoryComplete()
        }
    }

    private func markStoryComplete() {
        guard var story = currentStory else { return }
        story.isComplete = true
        story.completedAt = Date()
        currentStory = story
        saveStory()

        // Show final celebration
        showCelebration = true
    }

    // MARK: - AI Integration
    func generateFollowUp(for answer: String) async {
        guard let aiService = aiService,
              let card = currentCard,
              let story = currentStory else { return }

        isLoading = true
        errorMessage = nil

        do {
            let context = StoryContext(from: story)
            let followUp = try await aiService.generateFollowUp(
                for: card.question,
                answer: answer,
                context: context
            )

            // Update card with follow-up
            // In a real implementation, you'd add this to the UI
            print("Follow-up: \(followUp)")

        } catch {
            errorMessage = "Failed to generate follow-up: \(error.localizedDescription)"
        }

        isLoading = false
    }

    func enhanceDrawingDescription(_ description: String) async -> String? {
        guard let aiService = aiService,
              let story = currentStory else { return nil }

        isLoading = true

        do {
            let context = StoryContext(from: story)
            let enhanced = try await aiService.enhanceDrawingDescription(
                description: description,
                context: context
            )
            isLoading = false
            return enhanced
        } catch {
            errorMessage = "Failed to enhance description: \(error.localizedDescription)"
            isLoading = false
            return nil
        }
    }

    func generateImage(from description: String) async -> UIImage? {
        guard let imageService = imageService else { return nil }

        isLoading = true

        do {
            let image = try await imageService.generateImage(from: description)
            isLoading = false
            return image
        } catch {
            errorMessage = "Failed to generate image: \(error.localizedDescription)"
            isLoading = false
            return nil
        }
    }

    func enhanceDrawing(_ image: UIImage, description: String) async -> UIImage? {
        guard let imageService = imageService else { return nil }

        isLoading = true

        do {
            let enhanced = try await imageService.enhanceDrawing(
                image,
                description: description,
                strength: 0.5
            )
            isLoading = false
            return enhanced
        } catch {
            errorMessage = "Failed to enhance drawing: \(error.localizedDescription)"
            isLoading = false
            return nil
        }
    }

    // MARK: - Progress Info
    func getProgressPercentage() -> Double {
        return currentStory?.completionPercentage ?? 0.0
    }

    func getProgressText() -> String {
        guard let story = currentStory else {
            return "Getting started..."
        }

        if story.isComplete {
            return "Story Complete! 🎉"
        }

        return story.getSessionInfo()
    }

    func getSectionProgress() -> String {
        guard let section = currentSection else {
            return "0/0"
        }

        let completed = section.responses.values.filter { $0.isComplete }.count
        return "\(completed)/\(section.cards.count)"
    }
}
