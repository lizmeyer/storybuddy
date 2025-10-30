//
//  Section.swift
//  StoryBuddy
//
//  Story section model (Character, Setting, Beginning, Obstacles, Ending)
//

import Foundation

enum SectionType: String, Codable, CaseIterable {
    case character = "Character"
    case setting = "Setting"
    case beginning = "Beginning"
    case obstacles = "Obstacles"
    case ending = "Ending"

    var order: Int {
        switch self {
        case .character: return 1
        case .setting: return 2
        case .beginning: return 3
        case .obstacles: return 4
        case .ending: return 5
        }
    }

    var emoji: String {
        switch self {
        case .character: return "👤"
        case .setting: return "🌍"
        case .beginning: return "🚀"
        case .obstacles: return "⚡"
        case .ending: return "✨"
        }
    }

    var description: String {
        switch self {
        case .character:
            return "Let's create your main character!"
        case .setting:
            return "Where does your story happen?"
        case .beginning:
            return "How does your story begin?"
        case .obstacles:
            return "What challenges do they face?"
        case .ending:
            return "How does your story end?"
        }
    }
}

struct Section: Identifiable, Codable {
    let id: UUID
    let storyId: UUID
    let type: SectionType
    let order: Int
    var cards: [Card]
    var responses: [UUID: Response]  // cardId -> Response
    var isComplete: Bool
    var completedAt: Date?

    init(
        id: UUID = UUID(),
        storyId: UUID,
        type: SectionType,
        order: Int,
        cards: [Card] = [],
        responses: [UUID: Response] = [:],
        isComplete: Bool = false,
        completedAt: Date? = nil
    ) {
        self.id = id
        self.storyId = storyId
        self.type = type
        self.order = order
        self.cards = cards
        self.responses = responses
        self.isComplete = isComplete
        self.completedAt = completedAt
    }

    // MARK: - Helper Methods
    var completionPercentage: Double {
        guard !cards.isEmpty else { return 0 }
        let completedCards = responses.values.filter { $0.isComplete }.count
        return Double(completedCards) / Double(cards.count)
    }

    var currentCardIndex: Int {
        for (index, card) in cards.enumerated() {
            if responses[card.id]?.isComplete != true {
                return index
            }
        }
        return cards.count - 1
    }

    var nextIncompleteCard: Card? {
        return cards.first { responses[$0.id]?.isComplete != true }
    }

    mutating func addResponse(_ response: Response, for cardId: UUID) {
        responses[cardId] = response
        checkCompletion()
    }

    private mutating func checkCompletion() {
        let allComplete = cards.allSatisfy { card in
            card.isOptional || responses[card.id]?.isComplete == true
        }
        if allComplete && !isComplete {
            isComplete = true
            completedAt = Date()
        }
    }
}

// MARK: - Section Factory
extension Section {
    static func createSection(type: SectionType, storyId: UUID) -> Section {
        let sectionId = UUID()
        let cards: [Card]

        switch type {
        case .character:
            cards = Card.characterCards(sectionId: sectionId)
        case .setting:
            cards = Card.settingCards(sectionId: sectionId)
        case .beginning:
            cards = Card.beginningCards(sectionId: sectionId)
        case .obstacles:
            cards = Card.obstaclesCards(sectionId: sectionId)
        case .ending:
            cards = Card.endingCards(sectionId: sectionId)
        }

        return Section(
            id: sectionId,
            storyId: storyId,
            type: type,
            order: type.order,
            cards: cards
        )
    }
}
