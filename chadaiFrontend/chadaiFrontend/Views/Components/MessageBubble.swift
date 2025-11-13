//
//  MessageBubble.swift
//  chadaiFrontend
//
//  Chat message bubble component for Chat with Chad.
//

import SwiftUI

struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role.isUser {
                Spacer(minLength: 60)
            }

            VStack(alignment: message.role.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(message.role.isUser ? .black : .white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(message.role.isUser ? Color(red: 229/255, green: 229/255, blue: 234/255) : ChadTheme.primary)
                    )

                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.horizontal, 4)
            }

            if !message.role.isUser {
                Spacer(minLength: 60)
            }
        }
        .padding(.horizontal, ChadTheme.screenPadding)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 12) {
        MessageBubble(message: ChatMessage(role: .user, content: "How do I start a conversation with someone new?"))
        MessageBubble(message: ChatMessage(role: .assistant, content: "Start with confidence! Make eye contact, smile, and open with something genuine. Ask about their interests or make a casual observation about your surroundings."))
    }
    .chadBackground()
}
