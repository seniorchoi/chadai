//
//  ChatViewModel.swift
//  chadaiFrontend
//
//  ViewModel for Chat with Chad screen.
//

import Foundation
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var messages: [ChatMessage] = []
    @Published var currentInput: String = ""
    @Published var isLoading: Bool = false
    @Published var showError: Bool = false
    @Published var errorMessage: String = ""

    // MARK: - Private Properties

    private let apiService = ChadAPIService.shared

    // MARK: - Initialization

    init() {
        // Optional: Add welcome message
        addWelcomeMessage()
    }

    // MARK: - Public Methods

    func sendMessage() {
        let trimmedInput = currentInput.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedInput.isEmpty else {
            return
        }

        // Add user message
        let userMessage = ChatMessage(role: .user, content: trimmedInput)
        messages.append(userMessage)

        // Clear input
        currentInput = ""

        // Show loading
        isLoading = true

        Task {
            do {
                // Call API with full conversation
                let reply = try await apiService.sendChatMessage(messages: messages)

                // Add Chad's response
                await MainActor.run {
                    let assistantMessage = ChatMessage(role: .assistant, content: reply)
                    self.messages.append(assistantMessage)
                    self.isLoading = false
                }
            } catch let error as APIError {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = "An unexpected error occurred: \(error.localizedDescription)"
                    self.showError = true
                    self.isLoading = false
                }
            }
        }
    }

    func clearConversation() {
        messages.removeAll()
        addWelcomeMessage()
    }

    // MARK: - Private Methods

    private func addWelcomeMessage() {
        let welcomeMessage = ChatMessage(
            role: .assistant,
            content: "Hey! I'm Chad, your dating coach. Ask me anything about texting, dating advice, or how to keep the conversation flowing. What's on your mind?"
        )
        messages.append(welcomeMessage)
    }
}
