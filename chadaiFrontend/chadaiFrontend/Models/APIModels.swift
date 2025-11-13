//
//  APIModels.swift
//  chadaiFrontend
//
//  Data models for Chad AI API requests and responses.
//

import Foundation

// MARK: - API Response Models

/// Response from text generation endpoint
struct TextGenerationResponse: Codable {
    let reply: String
    let requestId: Int?

    enum CodingKeys: String, CodingKey {
        case reply
        case requestId = "request_id"
    }
}

/// Response from image generation endpoint
struct ImageGenerationResponse: Codable {
    let reply: String
    let extractedText: String?
    let requestId: Int?

    enum CodingKeys: String, CodingKey {
        case reply
        case extractedText = "extracted_text"
        case requestId = "request_id"
    }
}

/// Generic error response from API
struct APIErrorResponse: Codable {
    let error: String
}

// MARK: - API Request Models

/// Request body for text generation
struct TextGenerationRequest: Codable {
    let message: String
}

// MARK: - Helper Enums

/// API endpoint paths
enum APIEndpoint {
    case generateText
    case generateImage
    case health

    var path: String {
        switch self {
        case .generateText:
            return "/generate/text"
        case .generateImage:
            return "/generate/image"
        case .health:
            return "/health"
        }
    }
}

/// API errors
enum APIError: LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case serverError(String)
    case networkError(Error)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL"
        case .noData:
            return "No data received from server"
        case .decodingError:
            return "Failed to parse server response"
        case .serverError(let message):
            return message
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        }
    }
}
