//
//  UploadViewModel.swift
//  chadaiFrontend
//
//  ViewModel for screenshot upload screen.
//

import Foundation
import UIKit
import SwiftUI

@MainActor
class UploadViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var selectedImage: UIImage?
    @Published var isLoading = false
    @Published var showImagePicker = false
    @Published var navigateToResponse = false
    @Published var showError = false

    @Published var response: String?
    @Published var extractedText: String?
    @Published var errorMessage = ""

    // MARK: - Private Properties

    private let apiService = ChadAPIService.shared

    // MARK: - Public Methods

    func generateResponse() {
        guard let image = selectedImage else {
            errorMessage = "Please select an image first"
            showError = true
            return
        }

        isLoading = true
        errorMessage = ""

        Task {
            do {
                let result = try await apiService.uploadScreenshot(image: image)

                // Update UI on main thread
                await MainActor.run {
                    self.response = result.reply
                    self.extractedText = result.extractedText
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
        selectedImage = nil
        response = nil
        extractedText = nil
        navigateToResponse = false
        errorMessage = ""
    }
}
