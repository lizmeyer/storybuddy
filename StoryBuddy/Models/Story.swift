//
//  Story.swift
//  StoryBuddy
//
//  Main story model containing all sections and responses
//

import Foundation

struct Story: Identifiable, Codable {
    let id: UUID
    var title: String?
    var authorName: String?  // Kid's name
    var createdAt: Date
    var lastModifiedAt: Date
    var sections: [Section]
    var isComplete: Bool
    var completedAt: Date?

    // Story metadata
    var characterName: String?  // Cached from Character section
    var settingName: String?    // Cached from Setting section

    init(
        id: UUID = UUID(),
        title: String? = nil,
        authorName: String? = nil,
        createdAt: Date = Date(),
        lastModifiedAt: Date = Date(),
        sections: [Section] = [],
        isComplete: Bool = false,
        completedAt: Date? = nil,
        characterName: String? = nil,
        settingName: String? = nil
    ) {
        self.id = id
        self.title = title
        self.authorName = authorName
        self.createdAt = createdAt
        self.lastModifiedAt = lastModifiedAt
        self.sections = sections
        self.isComplete = isComplete
        self.completedAt = completedAt
        self.characterName = characterName
        self.settingName = settingName
    }

    // MARK: - Factory Method
    static func createNew() -> Story {
        let storyId = UUID()
        let sections = SectionType.allCases.map { type in
            Section.createSection(type: type, storyId: storyId)
        }

        return Story(
            id: storyId,
            sections: sections.sorted { $0.order < $1.order }
        )
    }

    // MARK: - Helper Methods
    var completionPercentage: Double {
        guard !sections.isEmpty else { return 0 }
        let totalPercentage = sections.reduce(0.0) { $0 + $1.completionPercentage }
        return totalPercentage / Double(sections.count)
    }

    var currentSection: Section? {
        return sections.first { !$0.isComplete } ?? sections.last
    }

    var currentSectionIndex: Int {
        if let index = sections.firstIndex(where: { !$0.isComplete }) {
            return index
        }
        return sections.count - 1
    }

    var nextSection: Section? {
        guard let currentSection = currentSection else { return nil }
        if currentSection.isComplete {
            let currentIndex = sections.firstIndex { $0.id == currentSection.id } ?? 0
            let nextIndex = currentIndex + 1
            return nextIndex < sections.count ? sections[nextIndex] : nil
        }
        return currentSection
    }

    mutating func updateSection(_ section: Section) {
        if let index = sections.firstIndex(where: { $0.id == section.id }) {
            sections[index] = section
            lastModifiedAt = Date()
            checkCompletion()
            updateMetadata()
        }
    }

    private mutating func checkCompletion() {
        let allComplete = sections.allSatisfy { $0.isComplete }
        if allComplete && !isComplete {
            isComplete = true
            completedAt = Date()
        }
    }

    private mutating func updateMetadata() {
        // Cache character name from Character section
        if let characterSection = sections.first(where: { $0.type == .character }) {
            if let nameCard = characterSection.cards.first,
               let response = characterSection.responses[nameCard.id] {
                characterName = response.textContent
            }
        }

        // Cache setting from Setting section
        if let settingSection = sections.first(where: { $0.type == .setting }) {
            if let settingCard = settingSection.cards.first,
               let response = settingSection.responses[settingCard.id] {
                settingName = response.textContent
            }
        }

        // Generate title if not set
        if title == nil, let char = characterName, let setting = settingName {
            title = "The Adventure of \(char) in \(setting)"
        } else if title == nil, let char = characterName {
            title = "\(char)'s Story"
        }
    }

    // MARK: - Story Compilation
    func compileNarrative() -> String {
        var narrative = ""

        // Title
        if let storyTitle = title {
            narrative += "# \(storyTitle)\n\n"
        }

        // Author
        if let author = authorName {
            narrative += "*By \(author)*\n\n"
        }

        narrative += "---\n\n"

        // Compile each section
        for section in sections.sorted(by: { $0.order < $1.order }) {
            guard section.isComplete else { continue }

            narrative += "## \(section.type.rawValue)\n\n"

            for card in section.cards.sorted(by: { $0.order < $1.order }) {
                guard let response = section.responses[card.id],
                      response.isComplete else { continue }

                if let text = response.textContent, !text.isEmpty {
                    narrative += "\(text)\n\n"
                }

                if response.hasDrawing {
                    narrative += "*[Illustration: \(card.drawingPrompt ?? "Drawing")]*\n\n"
                }
            }

            narrative += "\n"
        }

        return narrative
    }

    // MARK: - Progress Summary
    func getProgressSummary() -> String {
        let completedSections = sections.filter { $0.isComplete }.count
        return "You've completed \(completedSections) of \(sections.count) sections!"
    }

    // MARK: - Session Info
    func getSessionInfo() -> String {
        guard let current = currentSection else {
            return "Your story is complete!"
        }

        let sectionName = current.type.rawValue
        let cardProgress = current.responses.values.filter { $0.isComplete }.count
        let totalCards = current.cards.count

        return "Continue with \(sectionName) - Card \(cardProgress + 1) of \(totalCards)"
    }
}
