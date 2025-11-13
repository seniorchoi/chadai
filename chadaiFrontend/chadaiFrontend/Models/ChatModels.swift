//
//  ChatModels.swift
//  chadaiFrontend
//
//  Data models for Chat with Chad feature.
//

import Foundation

// MARK: - Chat Message Model

struct ChatMessage: Identifiable, Codable {
    let id: UUID
    let role: MessageRole
    let content: String
    let timestamp: Date

    init(role: MessageRole, content: String) {
        self.id = UUID()
        self.role = role
        self.content = content
        self.timestamp = Date()
    }

    enum CodingKeys: String, CodingKey {
        case id, role, content, timestamp
    }
}

// MARK: - Message Role

enum MessageRole: String, Codable {
    case user
    case assistant

    var isUser: Bool {
        return self == .user
    }
}

// MARK: - Chat API Request

struct ChatRequest: Codable {
    let messages: [[String: String]]

    init(messages: [ChatMessage]) {
        self.messages = messages.map { message in
            ["role": message.role.rawValue, "content": message.content]
        }
    }
}

// MARK: - Chat API Response

struct ChatResponse: Codable {
    let reply: String
    let requestId: Int?

    enum CodingKeys: String, CodingKey {
        case reply
        case requestId = "request_id"
    }
}
