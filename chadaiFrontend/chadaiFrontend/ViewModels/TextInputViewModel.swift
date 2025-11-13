//
//  TextInputViewModel.swift
//  chadaiFrontend
//
//  ViewModel for text input screen.
//

import Foundation
import SwiftUI

@MainActor
class TextInputViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var messageText = ""
    @Published var isLoading = false
    @Published var navigateToResponse = false
    @Published var showError = false

    @Published var response: String?
    @Published var errorMessage = ""

    // MARK: - Private Properties

    private let apiService = ChadAPIService.shared

    // MARK: - Public Methods

    func generateResponse() {
        let trimmedMessage = messageText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedMessage.isEmpty else {
            errorMessage = "Please enter a message"
            showError = true
            return
        }

        isLoading = true
        errorMessage = ""

        Task {
            do {
                let result = try await apiService.generateFromText(message: trimmedMessage)

                // Update UI on main thread
                await MainActor.run {
                    self.response = result
                    self.isLoading = false
                    self.navigateToResponse = true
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

    func resetState() {
        messageText = ""
        response = nil
        navigateToResponse = false
        errorMessage = ""
    }
}
