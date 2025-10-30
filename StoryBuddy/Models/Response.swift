//
//  Response.swift
//  StoryBuddy
//
//  User's response to a card
//

import Foundation
import UIKit

struct Response: Identifiable, Codable {
    let id: UUID
    let cardId: UUID
    let timestamp: Date
    let inputMethod: String  // "voice", "typing", "drawing"

    // Text response
    var textContent: String?

    // Drawing response
    var drawingImagePath: String?  // File path to saved drawing
    var enhancedImagePath: String? // File path to AI-enhanced version
    var selectedVersion: DrawingVersion?  // Which version kid chose

    // Metadata
    var isComplete: Bool
    var voiceTranscript: String?  // Original voice input before any edits

    init(
        id: UUID = UUID(),
        cardId: UUID,
        timestamp: Date = Date(),
        inputMethod: String,
        textContent: String? = nil,
        drawingImagePath: String? = nil,
        enhancedImagePath: String? = nil,
        selectedVersion: DrawingVersion? = nil,
        isComplete: Bool = false,
        voiceTranscript: String? = nil
    ) {
        self.id = id
        self.cardId = cardId
        self.timestamp = timestamp
        self.inputMethod = inputMethod
        self.textContent = textContent
        self.drawingImagePath = drawingImagePath
        self.enhancedImagePath = enhancedImagePath
        self.selectedVersion = selectedVersion
        self.isComplete = isComplete
        self.voiceTranscript = voiceTranscript
    }
}

enum DrawingVersion: String, Codable {
    case original
    case enhanced
    case both
}

// MARK: - Helper Methods
extension Response {
    var hasText: Bool {
        return textContent != nil && !textContent!.isEmpty
    }

    var hasDrawing: Bool {
        return drawingImagePath != nil || enhancedImagePath != nil
    }

    var finalImagePath: String? {
        switch selectedVersion {
        case .original:
            return drawingImagePath
        case .enhanced:
            return enhancedImagePath
        case .both:
            return enhancedImagePath  // Use enhanced as primary in story
        case .none:
            return drawingImagePath ?? enhancedImagePath
        }
    }
}
