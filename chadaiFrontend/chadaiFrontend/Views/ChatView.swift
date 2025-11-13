//
//  ChatView.swift
//  chadaiFrontend
//
//  Chat with Chad - Interactive chatbot interface.
//

import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel = ChatViewModel()
    @FocusState private var isInputFocused: Bool
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Background gradient
            ChadTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }

                            // Loading indicator
                            if viewModel.isLoading {
                                HStack {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: ChadTheme.primary))
                                    Text("Chad is typing...")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                .padding(.horizontal, ChadTheme.screenPadding)
                                .id("loading")
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        // Auto-scroll to latest message
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                    .onChange(of: viewModel.isLoading) { _ in
                        if viewModel.isLoading {
                            withAnimation {
                                proxy.scrollTo("loading", anchor: .bottom)
                            }
                        }
                    }
                }

                // Input bar
                VStack(spacing: 0) {
                    Divider()
                        .background(Color.white.opacity(0.2))

                    HStack(spacing: 12) {
                        // Text field
                        TextField("Message Chad...", text: $viewModel.currentInput, axis: .vertical)
                            .textFieldStyle(.plain)
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.15))
                            )
                            .foregroundColor(.white)
                            .focused($isInputFocused)
                            .lineLimit(1...5)
                            .onSubmit {
                                if !viewModel.currentInput.isEmpty {
                                    viewModel.sendMessage()
                                }
                            }

                        // Send button
                        Button(action: {
                            isInputFocused = false
                            viewModel.sendMessage()
                        }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(viewModel.currentInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .white.opacity(0.3) : ChadTheme.primary)
                        }
                        .disabled(viewModel.currentInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)
                    .padding(.vertical, 12)
                }
                .background(ChadTheme.darkGray.opacity(0.3))
            }
        }
        .navigationTitle("Chat with Chad")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    viewModel.clearConversation()
                }) {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(ChadTheme.primary)
                }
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
        ChatView()
    }
}
