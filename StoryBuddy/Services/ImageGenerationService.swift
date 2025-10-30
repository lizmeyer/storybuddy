//
//  ImageGenerationService.swift
//  StoryBuddy
//
//  AI image generation and enhancement service
//  Supports Stable Diffusion and DALL-E
//

import Foundation
import UIKit

enum ImageProvider {
    case stableDiffusion
    case dalle
}

class ImageGenerationService {
    private let provider: ImageProvider
    private let apiKey: String
    private let baseURL: String

    init(provider: ImageProvider = .dalle, apiKey: String) {
        self.provider = provider
        self.apiKey = apiKey

        switch provider {
        case .stableDiffusion:
            self.baseURL = "https://api.stability.ai/v1/generation/stable-diffusion-xl-1024-v1-0/text-to-image"
        case .dalle:
            self.baseURL = "https://api.openai.com/v1/images/generations"
        }
    }

    // MARK: - Image Generation
    /// Generate an image from a text description
    func generateImage(from description: String) async throws -> UIImage {
        switch provider {
        case .dalle:
            return try await generateWithDALLE(description: description)
        case .stableDiffusion:
            return try await generateWithStableDiffusion(description: description)
        }
    }

    /// Enhance a kid's drawing with AI while maintaining recognizable elements
    func enhanceDrawing(
        _ originalImage: UIImage,
        description: String,
        strength: Float = 0.5  // How much to transform (0.3-0.7 recommended)
    ) async throws -> UIImage {
        // For MVP, we'll use image-to-image with description
        // This requires converting the kid's drawing to base64 and using img2img API

        switch provider {
        case .dalle:
            // DALL-E 2 supports variations
            return try await createVariation(of: originalImage)
        case .stableDiffusion:
            return try await enhanceWithStableDiffusion(
                originalImage: originalImage,
                description: description,
                strength: strength
            )
        }
    }

    // MARK: - DALL-E Methods
    private func generateWithDALLE(description: String) async throws -> UIImage {
        guard let url = URL(string: baseURL) else {
            throw ImageError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let enhancedPrompt = """
        \(description)
        Style: Watercolor illustration, storybook art, warm colors, kid-friendly,
        soft edges, whimsical, suitable for children's book
        """

        let requestBody: [String: Any] = [
            "model": "dall-e-3",
            "prompt": enhancedPrompt,
            "n": 1,
            "size": "1024x1024",
            "quality": "standard"
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ImageError.requestFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let dataArray = json["data"] as? [[String: Any]],
              let firstResult = dataArray.first,
              let imageURLString = firstResult["url"] as? String,
              let imageURL = URL(string: imageURLString) else {
            throw ImageError.invalidResponse
        }

        // Download the image
        let (imageData, _) = try await URLSession.shared.data(from: imageURL)
        guard let image = UIImage(data: imageData) else {
            throw ImageError.invalidImageData
        }

        return image
    }

    private func createVariation(of image: UIImage) async throws -> UIImage {
        // DALL-E variations endpoint
        let variationURL = "https://api.openai.com/v1/images/variations"
        guard let url = URL(string: variationURL) else {
            throw ImageError.invalidURL
        }

        // Convert image to PNG data
        guard let imageData = image.pngData() else {
            throw ImageError.invalidImageData
        }

        // Create multipart form data
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        var body = Data()

        // Add image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"drawing.png\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/png\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        // Add parameters
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"n\"\r\n\r\n".data(using: .utf8)!)
        body.append("1\r\n".data(using: .utf8)!)

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"size\"\r\n\r\n".data(using: .utf8)!)
        body.append("1024x1024\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ImageError.requestFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let dataArray = json["data"] as? [[String: Any]],
              let firstResult = dataArray.first,
              let imageURLString = firstResult["url"] as? String,
              let imageURL = URL(string: imageURLString) else {
            throw ImageError.invalidResponse
        }

        let (imageData, _) = try await URLSession.shared.data(from: imageURL)
        guard let enhancedImage = UIImage(data: imageData) else {
            throw ImageError.invalidImageData
        }

        return enhancedImage
    }

    // MARK: - Stable Diffusion Methods
    private func generateWithStableDiffusion(description: String) async throws -> UIImage {
        guard let url = URL(string: baseURL) else {
            throw ImageError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")

        let enhancedPrompt = """
        \(description), watercolor illustration, children's storybook art,
        warm colors, soft edges, whimsical, kid-friendly, high quality
        """

        let requestBody: [String: Any] = [
            "text_prompts": [
                ["text": enhancedPrompt, "weight": 1]
            ],
            "cfg_scale": 7,
            "height": 1024,
            "width": 1024,
            "samples": 1,
            "steps": 30
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ImageError.requestFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let artifacts = json["artifacts"] as? [[String: Any]],
              let firstArtifact = artifacts.first,
              let base64String = firstArtifact["base64"] as? String,
              let imageData = Data(base64Encoded: base64String),
              let image = UIImage(data: imageData) else {
            throw ImageError.invalidResponse
        }

        return image
    }

    private func enhanceWithStableDiffusion(
        originalImage: UIImage,
        description: String,
        strength: Float
    ) async throws -> UIImage {
        // Stable Diffusion img2img endpoint
        let img2imgURL = "https://api.stability.ai/v1/generation/stable-diffusion-xl-1024-v1-0/image-to-image"
        guard let url = URL(string: img2imgURL) else {
            throw ImageError.invalidURL
        }

        guard let imageData = originalImage.pngData() else {
            throw ImageError.invalidImageData
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "Authorization")

        var body = Data()

        // Add init image
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"init_image\"; filename=\"drawing.png\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/png\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)

        // Add text prompt
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"text_prompts[0][text]\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(description), watercolor storybook art\r\n".data(using: .utf8)!)

        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"text_prompts[0][weight]\"\r\n\r\n".data(using: .utf8)!)
        body.append("1\r\n".data(using: .utf8)!)

        // Add image strength
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image_strength\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(strength)\r\n".data(using: .utf8)!)

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw ImageError.requestFailed
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let artifacts = json["artifacts"] as? [[String: Any]],
              let firstArtifact = artifacts.first,
              let base64String = firstArtifact["base64"] as? String,
              let enhancedData = Data(base64Encoded: base64String),
              let enhancedImage = UIImage(data: enhancedData) else {
            throw ImageError.invalidResponse
        }

        return enhancedImage
    }
}

// MARK: - Error Types
enum ImageError: Error, LocalizedError {
    case invalidURL
    case requestFailed
    case invalidResponse
    case invalidImageData
    case apiKeyMissing

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid image service URL"
        case .requestFailed:
            return "Image generation request failed"
        case .invalidResponse:
            return "Invalid response from image service"
        case .invalidImageData:
            return "Could not process image data"
        case .apiKeyMissing:
            return "Image service API key not configured"
        }
    }
}
