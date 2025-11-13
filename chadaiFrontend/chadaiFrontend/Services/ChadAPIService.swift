//
//  ChadAPIService.swift
//  chadaiFrontend
//
//  Network service for communicating with Chad AI backend.
//

import Foundation
import UIKit

/// Service for making API calls to Chad AI backend
actor ChadAPIService {
    // MARK: - Configuration

    /// Backend base URL (ngrok tunnel or localhost)
    private let baseURL: String

    /// Shared URLSession
    private let session: URLSession

    /// Singleton instance
    static let shared = ChadAPIService()

    // MARK: - Initialization

    private init() {
        // Use Heroku production URL
        self.baseURL = "https://chadai-backend-7019d7fb7d5b.herokuapp.com"

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: configuration)
    }

    // MARK: - Public API

    /// Generate pickup line from text message
    /// - Parameter message: The user's message text
    /// - Returns: Chad's flirty response
    func generateFromText(message: String) async throws -> String {
        let endpoint = baseURL + APIEndpoint.generateText.path

        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = TextGenerationRequest(message: message)
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await session.data(for: request)

        try validateResponse(response)

        // Try to decode error first
        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
            throw APIError.serverError(errorResponse.error)
        }

        // Decode successful response
        let result = try JSONDecoder().decode(TextGenerationResponse.self, from: data)
        return result.reply
    }

    /// Upload screenshot and generate pickup line
    /// - Parameter image: The screenshot image
    /// - Returns: Tuple of (Chad's response, extracted conversation text)
    func uploadScreenshot(image: UIImage) async throws -> (reply: String, extractedText: String?) {
        let endpoint = baseURL + APIEndpoint.generateImage.path

        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        // Convert image to JPEG data
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw APIError.serverError("Failed to process image")
        }

        // Create multipart form data
        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add image data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"image\"; filename=\"screenshot.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body

        let (data, response) = try await session.data(for: request)

        try validateResponse(response)

        // Try to decode error first
        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
            throw APIError.serverError(errorResponse.error)
        }

        // Decode successful response
        let result = try JSONDecoder().decode(ImageGenerationResponse.self, from: data)
        return (reply: result.reply, extractedText: result.extractedText)
    }

    /// Send chat message and get Chad's response
    /// - Parameter messages: Array of ChatMessage objects
    /// - Returns: Chad's response message
    func sendChatMessage(messages: [ChatMessage]) async throws -> String {
        let endpoint = baseURL + "/chat"

        guard let url = URL(string: endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let requestBody = ChatRequest(messages: messages)
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await session.data(for: request)

        try validateResponse(response)

        // Try to decode error first
        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
            throw APIError.serverError(errorResponse.error)
        }

        // Decode successful response
        let result = try JSONDecoder().decode(ChatResponse.self, from: data)
        return result.reply
    }

    /// Check backend health
    /// - Returns: True if backend is healthy
    func healthCheck() async -> Bool {
        let endpoint = baseURL + APIEndpoint.health.path

        guard let url = URL(string: endpoint) else {
            return false
        }

        do {
            let (_, response) = try await session.data(from: url)
            guard let httpResponse = response as? HTTPURLResponse else {
                return false
            }
            return httpResponse.statusCode == 200
        } catch {
            return false
        }
    }

    // MARK: - Private Helpers

    private func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError("Server returned status code \(httpResponse.statusCode)")
        }
    }
}
