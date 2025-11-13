//
//  ResponseView.swift
//  chadaiFrontend
//
//  Display Chad's response with action buttons.
//

import SwiftUI

enum SourceType {
    case screenshot
    case text
}

struct ResponseView: View {
    let response: String
    let extractedText: String?
    let sourceType: SourceType

    @State private var showCopiedAlert = false
    @State private var navigateToHome = false
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Background gradient
            ChadTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Header
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.green)

                    Text("Chad's Advice")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, 20)

                Text("Here's what you should send")
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))

                Spacer()
                    .frame(height: 20)

                // Original message context (if from text)
                if sourceType == .text, let originalMessage = extractedText {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("You said:")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.7))

                        Text(originalMessage)
                            .font(.body)
                            .foregroundColor(.white.opacity(0.9))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)
                }

                // Extracted conversation (if from screenshot)
                if sourceType == .screenshot, let conversation = extractedText {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Conversation:")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.7))

                        ScrollView {
                            Text(conversation)
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.7))
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxHeight: 120)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.05))
                        )
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)
                }

                // Chad's response (main focus)
                VStack(spacing: 12) {
                    Text("📨 Send This:")
                        .font(.headline)
                        .foregroundColor(.white)

                    ChatBubble(message: response)
                }

                Spacer()

                // Action buttons
                VStack(spacing: 16) {
                    // Copy button
                    Button(action: {
                        UIPasteboard.general.string = response
                        showCopiedAlert = true
                    }) {
                        HStack {
                            Image(systemName: "doc.on.doc.fill")
                                .font(.system(size: 20))
                            Text("Copy to Clipboard")
                                .font(ChadTheme.buttonTitle)
                        }
                        .foregroundColor(.white)
                    }
                    .chadPrimaryButton()
                    .padding(.horizontal, ChadTheme.screenPadding)

                    HStack(spacing: 16) {
                        // Try Again button
                        Button(action: {
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Try Again")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                        }
                        .chadSecondaryButton()

                        // Home button
                        Button(action: {
                            // Navigate back to root
                            dismiss()
                        }) {
                            HStack {
                                Image(systemName: "house.fill")
                                Text("Home")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                        }
                        .chadSecondaryButton()
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .overlay(
            // Copied alert
            Group {
                if showCopiedAlert {
                    VStack {
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Copied to clipboard!")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.8))
                        )
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 60)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showCopiedAlert = false
                            }
                        }
                    }
                }
            }
            .animation(.easeInOut, value: showCopiedAlert),
            alignment: .top
        )
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ResponseView(
            response: "Hey beautiful, I was just thinking about that smile of yours. Made my day brighter ☀️",
            extractedText: "Hope you're having a good day",
            sourceType: .text
        )
    }
}
