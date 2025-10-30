//
//  AIService.swift
//  StoryBuddy
//
//  GPT-4 integration for dynamic follow-up questions and story enhancement
//

import Foundation

class AIService {
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    // MARK: - Dynamic Follow-up Generation
    /// Generate a dynamic follow-up question based on the kid's response
    func generateFollowUp(
        for question: String,
        answer: String,
        context: StoryContext
    ) async throws -> String {
        let systemPrompt = """
        You are a Creative Companion helping a child aged 6-12 create a story.
        Your role is to be warm, supportive, and curious - like an encouraging older sibling.
        Generate ONE short, friendly follow-up question that helps the child expand their creative idea.
        Keep it simple, encouraging, and fun. Never criticize or correct their ideas.
        """

        let userPrompt = """
        The child was asked: "\(question)"
        They answered: "\(answer)"

        Story context so far:
        Character: \(context.characterName ?? "not set yet")
        Setting: \(context.settingName ?? "not set yet")

        Generate ONE short, encouraging follow-up question to help them add more detail.
        Make it conversational and warm.
        """

        return try await sendChatRequest(systemPrompt: systemPrompt, userPrompt: userPrompt)
    }

    // MARK: - Story Enhancement
    /// Polish and enhance the compiled story while keeping the kid's voice
    func enhanceStory(_ rawStory: String) async throws -> String {
        let systemPrompt = """
        You are helping format a story created by a child aged 6-12.
        Keep ALL of their creative ideas exactly as they are.
        Your job is only to:
        1. Add smooth transitions between sections
        2. Fix basic grammar without changing their voice
        3. Add paragraph breaks for readability
        4. Keep their exact words and ideas

        DO NOT add new plot points or change their story!
        """

        let userPrompt = """
        Format this story created by a child. Keep their voice and ideas intact:

        \(rawStory)
        """

        return try await sendChatRequest(systemPrompt: systemPrompt, userPrompt: userPrompt)
    }

    // MARK: - Story Completion Check
    /// Check if the story responses make sense together
    func validateStoryCoherence(story: Story) async throws -> ValidationResult {
        let narrative = story.compileNarrative()

        let systemPrompt = """
        You are reviewing a story created by a child aged 6-12.
        Check if the story sections connect together logically.
        Be generous - kids' stories don't need to be perfect!
        Only flag major issues like:
        - Character name changes inconsistently
        - Setting completely changes mid-story
        - Major plot contradictions
        """

        let userPrompt = """
        Review this story for basic coherence:

        \(narrative)

        Respond with either:
        VALID - if the story makes sense
        ISSUES: [brief, friendly description] - if there are major problems
        """

        let response = try await sendChatRequest(systemPrompt: systemPrompt, userPrompt: userPrompt)

        if response.starts(with: "VALID") {
            return ValidationResult(isValid: true, message: "Your story looks great!")
        } else if let issuesRange = response.range(of: "ISSUES:") {
            let issues = String(response[issuesRange.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
            return ValidationResult(isValid: false, message: issues)
        }

        return ValidationResult(isValid: true, message: "Your story is ready!")
    }

    // MARK: - Drawing Description Enhancement
    /// Enhance a kid's verbal description of their drawing for AI image generation
    func enhanceDrawingDescription(
        description: String,
        context: StoryContext
    ) async throws -> String {
        let systemPrompt = """
        You are helping generate an AI image based on a child's description.
        Take their simple description and create a detailed image generation prompt.
        Keep their core ideas but add artistic details.
        Style: Watercolor illustration, kid-friendly, warm colors, storybook quality.
        """

        let userPrompt = """
        Child's description: "\(description)"

        Story context:
        Character: \(context.characterName ?? "unknown")
        Setting: \(context.settingName ?? "unknown")

        Create a detailed image generation prompt (under 200 characters) that captures their idea.
        """

        return try await sendChatRequest(systemPrompt: systemPrompt, userPrompt: userPrompt)
    }

    // MARK: - Private Helper Methods
    private func sendChatRequest(systemPrompt: String, userPrompt: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw AIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let requestBody: [String: Any] = [
            "model": "gpt-4",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userPrompt]
            ],
            "temperature": 0.7,
            "max_tokens": 500
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw AIError.requestFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.invalidResponse
        }

        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - Supporting Types
struct StoryContext {
    var characterName: String?
    var settingName: String?
    var currentSection: SectionType?

    init(from story: Story) {
        self.characterName = story.characterName
        self.settingName = story.settingName
        self.currentSection = story.currentSection?.type
    }
}

struct ValidationResult {
    let isValid: Bool
    let message: String
}

enum AIError: Error, LocalizedError {
    case invalidURL
    case requestFailed
    case invalidResponse
    case apiKeyMissing

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .requestFailed:
            return "API request failed"
        case .invalidResponse:
            return "Invalid API response"
        case .apiKeyMissing:
            return "API key not configured"
        }
    }
}
