//
//  Card.swift
//  StoryBuddy
//
//  Core card model representing individual story prompts
//

import Foundation

enum CardType {
    case text          // Simple text question
    case drawing       // Drawing prompt
    case choice        // Multiple choice
}

enum InputMethod {
    case voice
    case typing
    case drawing
}

struct Card: Identifiable, Codable {
    let id: UUID
    let sectionId: UUID
    let order: Int
    let question: String
    let type: CardType
    let isOptional: Bool
    let followUpPrompts: [String]?  // Dynamic follow-ups from GPT-4

    // For drawing cards
    let drawingPrompt: String?
    let allowDescribeInstead: Bool

    // For choice cards
    let choices: [String]?

    init(
        id: UUID = UUID(),
        sectionId: UUID,
        order: Int,
        question: String,
        type: CardType = .text,
        isOptional: Bool = false,
        followUpPrompts: [String]? = nil,
        drawingPrompt: String? = nil,
        allowDescribeInstead: Bool = true,
        choices: [String]? = nil
    ) {
        self.id = id
        self.sectionId = sectionId
        self.order = order
        self.question = question
        self.type = type
        self.isOptional = isOptional
        self.followUpPrompts = followUpPrompts
        self.drawingPrompt = drawingPrompt
        self.allowDescribeInstead = allowDescribeInstead
        self.choices = choices
    }
}

// MARK: - Predefined Cards for Each Section

extension Card {

    // MARK: Character Section Cards (5-8 cards)
    static func characterCards(sectionId: UUID) -> [Card] {
        return [
            Card(
                sectionId: sectionId,
                order: 1,
                question: "Let's create your main character! What's their name?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 2,
                question: "Is your character a human, an animal, a creature, or something else?",
                type: .text,
                followUpPrompts: ["Tell me more about what makes them special!"]
            ),
            Card(
                sectionId: sectionId,
                order: 3,
                question: "What does your character want more than anything in the world?",
                type: .text,
                followUpPrompts: ["Why is this so important to them?"]
            ),
            Card(
                sectionId: sectionId,
                order: 4,
                question: "What is your character afraid of?",
                type: .text,
                followUpPrompts: ["What would happen if they faced this fear?"]
            ),
            Card(
                sectionId: sectionId,
                order: 5,
                question: "What's a word that describes your character's personality?",
                type: .text,
                followUpPrompts: ["Can you give me an example of when they act this way?"]
            ),
            Card(
                sectionId: sectionId,
                order: 6,
                question: "Would you like to draw your character? You can draw or describe them!",
                type: .drawing,
                isOptional: false,
                drawingPrompt: "Draw what your character looks like",
                allowDescribeInstead: true
            )
        ]
    }

    // MARK: Setting Section Cards (4-6 cards)
    static func settingCards(sectionId: UUID) -> [Card] {
        return [
            Card(
                sectionId: sectionId,
                order: 1,
                question: "Where does your story take place?",
                type: .text,
                followUpPrompts: ["What does this place look like?"]
            ),
            Card(
                sectionId: sectionId,
                order: 2,
                question: "What makes this place special or different from other places?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 3,
                question: "Is this in the past, present, or future? Or maybe a magical time?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 4,
                question: "What kind of things can happen in this place that might not happen anywhere else?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 5,
                question: "Would you like to draw the place where your story happens?",
                type: .drawing,
                isOptional: true,
                drawingPrompt: "Draw your story's setting",
                allowDescribeInstead: true
            )
        ]
    }

    // MARK: Beginning Section Cards (3-5 cards)
    static func beginningCards(sectionId: UUID) -> [Card] {
        return [
            Card(
                sectionId: sectionId,
                order: 1,
                question: "Describe a normal day in your character's life before anything changes.",
                type: .text,
                followUpPrompts: ["What does your character usually do?"]
            ),
            Card(
                sectionId: sectionId,
                order: 2,
                question: "Now something happens that changes everything! What happens?",
                type: .text,
                followUpPrompts: ["This is the moment the adventure begins!"]
            ),
            Card(
                sectionId: sectionId,
                order: 3,
                question: "How does your character react when this happens?",
                type: .text,
                followUpPrompts: ["What do they think? What do they feel?"]
            ),
            Card(
                sectionId: sectionId,
                order: 4,
                question: "What does your character decide to do about it?",
                type: .text
            )
        ]
    }

    // MARK: Obstacles Section Cards (3-5 cards)
    static func obstaclesCards(sectionId: UUID) -> [Card] {
        return [
            Card(
                sectionId: sectionId,
                order: 1,
                question: "What's the first big challenge your character faces?",
                type: .text,
                followUpPrompts: ["What makes this so hard for them?"]
            ),
            Card(
                sectionId: sectionId,
                order: 2,
                question: "How do they try to overcome this challenge?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 3,
                question: "Then an even bigger challenge appears! What goes wrong?",
                type: .text,
                followUpPrompts: ["Things are getting harder!"]
            ),
            Card(
                sectionId: sectionId,
                order: 4,
                question: "At the hardest moment, what does your character do?",
                type: .text,
                followUpPrompts: ["This is the toughest part of their journey!"]
            )
        ]
    }

    // MARK: Ending Section Cards (3-4 cards)
    static func endingCards(sectionId: UUID) -> [Card] {
        return [
            Card(
                sectionId: sectionId,
                order: 1,
                question: "We've reached the big moment! How does your character face their biggest challenge?",
                type: .text,
                followUpPrompts: ["What happens in this exciting moment?"]
            ),
            Card(
                sectionId: sectionId,
                order: 2,
                question: "How does everything work out in the end?",
                type: .text
            ),
            Card(
                sectionId: sectionId,
                order: 3,
                question: "How has your character changed from the beginning of the story?",
                type: .text,
                followUpPrompts: ["What did they learn?"]
            ),
            Card(
                sectionId: sectionId,
                order: 4,
                question: "How does your story end? What happens to your character?",
                type: .text
            )
        ]
    }
}
