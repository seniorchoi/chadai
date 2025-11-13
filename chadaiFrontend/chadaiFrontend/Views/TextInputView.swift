//
//  TextInputView.swift
//  chadaiFrontend
//
//  Screen for typing message and getting Chad's pickup line.
//

import SwiftUI

struct TextInputView: View {
    @StateObject private var viewModel = TextInputViewModel()
    @Environment(\.dismiss) var dismiss
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        ZStack {
            // Background gradient (tap to dismiss keyboard)
            ChadTheme.backgroundGradient
                .ignoresSafeArea()
                .onTapGesture {
                    isTextFieldFocused = false
                }

            VStack(spacing: 32) {
                // Header
                Text("Get a Pickup Line")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 20)

                Text("Paste your entire conversation, and Chad will craft the perfect response")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, ChadTheme.screenPadding)

                // Text editor
                VStack(alignment: .leading, spacing: 12) {
                    Text("Conversation")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, ChadTheme.screenPadding)

                    ZStack(alignment: .topLeading) {
                        // TextEditor with clean background
                        TextEditor(text: $viewModel.messageText)
                            .frame(height: 238)
                            .padding(16)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(.black)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.95))
                            )
                            .focused($isTextFieldFocused)

                        // Placeholder overlay
                        if viewModel.messageText.isEmpty {
                            Text("Paste your full conversation here...\n\nYou: Hey! How's it going?\nHer: Good! Just finished work.\nYou: Want to grab dinner tonight?")
                                .font(.body)
                                .foregroundColor(Color.gray.opacity(0.6))
                                .padding(.horizontal, 24)
                                .padding(.top, 24)
                                .allowsHitTesting(false)
                        }
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)

                    Text("\(viewModel.messageText.count) characters")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .padding(.horizontal, ChadTheme.screenPadding)
                }

                Spacer()

                // Generate button
                Button(action: {
                    isTextFieldFocused = false
                    viewModel.generateResponse()
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        HStack {
                            Image(systemName: "sparkles")
                                .font(.system(size: 20))
                            Text("Generate Pickup Line")
                                .font(ChadTheme.buttonTitle)
                        }
                        .foregroundColor(.white)
                    }
                }
                .chadPrimaryButton()
                .padding(.horizontal, ChadTheme.screenPadding)
                .disabled(viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
                .opacity(viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                .padding(.bottom, 15)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $viewModel.navigateToResponse) {
            if let response = viewModel.response {
                ResponseView(
                    response: response,
                    extractedText: viewModel.messageText,
                    sourceType: .text
                )
            }
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        TextInputView()
    }
}
