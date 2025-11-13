//
//  HomeView.swift
//  chadaiFrontend
//
//  Home screen with Chad logo and main action buttons.
//

import SwiftUI

struct HomeView: View {
    @State private var showMenu = false
    @State private var navigateToUpload = false
    @State private var navigateToText = false
    @State private var navigateToChat = false
    @State private var showHowItWorks = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Background gradient
            ChadTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar with hamburger menu
                HStack {
                    Button(action: { showMenu.toggle() }) {
                        Image(systemName: "line.3.horizontal")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(ChadTheme.primary)
                    }
                    Spacer()
                }
                .padding(.horizontal, ChadTheme.screenPadding)
                .padding(.top, 12)

                Spacer()
                    .frame(height: 60)

                // Logo area: Avatar + ChadAI text
                VStack(alignment: .center, spacing: 10) {
                    // Chad avatar (custom image)
                    Image("chadImg")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 75, height: 75)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: 3)
                        )

                    // ChadAI text logo (below avatar)
                    HStack(spacing: 4) {
                        // "Chad" text with white outline, pink fill
                        ChadTextWithOutline(text: "Chad")

                        // "AI" text with white outline, black fill
                        AITextWithOutline(text: "AI")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, ChadTheme.screenPadding)

                Spacer()
                    .frame(height: ChadTheme.logoToButtonSpacing)

                // Main action buttons
                VStack(spacing: ChadTheme.buttonSpacing) {
                    // Upload Screenshot button
                    NavigationLink(
                        destination: ScreenshotUploadView(),
                        isActive: $navigateToUpload
                    ) {
                        EmptyView()
                    }

                    ChadActionButton(
                        icon: "camera.viewfinder",
                        title: "UPLOAD A SCREENSHOT",
                        subtitle: "Get advice on how to respond"
                    ) {
                        navigateToUpload = true
                    }

                    // Get Pickup Line button
                    NavigationLink(
                        destination: TextInputView(),
                        isActive: $navigateToText
                    ) {
                        EmptyView()
                    }

                    ChadActionButton(
                        icon: "message.fill",
                        title: "GET A PICKUP LINE",
                        subtitle: "Let Chad give you opening lines"
                    ) {
                        navigateToText = true
                    }

                    // Chat with Chad button
                    NavigationLink(
                        destination: ChatView(),
                        isActive: $navigateToChat
                    ) {
                        EmptyView()
                    }

                    ChadActionButton(
                        icon: "bubble.left.and.bubble.right.fill",
                        title: "CHAT WITH CHAD",
                        subtitle: "Ask questions, get advice"
                    ) {
                        navigateToChat = true
                    }
                }
                .padding(.horizontal, ChadTheme.screenPadding)

                Spacer()
            }

            // Hamburger menu overlay (simple version for MVP)
            if showMenu {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        showMenu = false
                    }

                VStack(alignment: .leading, spacing: 20) {
                    HStack {
                        Text("Menu")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Spacer()

                        Button(action: { showMenu = false }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(.white)
                        }
                    }
                    .padding()

                    Divider()
                        .background(Color.white.opacity(0.3))

                    // Menu items
                    MenuButton(icon: "house.fill", title: "Home") {
                        showMenu = false
                    }

                    MenuButton(icon: "questionmark.circle.fill", title: "How it works") {
                        showMenu = false
                        showHowItWorks = true
                    }

                    Spacer()
                }
                .frame(width: 280)
                .background(ChadTheme.darkGray)
                .transition(.move(edge: .leading))
            }
        }
        .navigationBarHidden(true)
        .animation(.easeInOut, value: showMenu)
        .sheet(isPresented: $showHowItWorks) {
            HowItWorksView()
        }
    }
}

// MARK: - How It Works View

struct HowItWorksView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            ChadTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Header
                HStack {
                    Text("How It Works")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Spacer()

                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, ChadTheme.screenPadding)
                .padding(.top, 20)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Step 1
                        HowItWorksStep(
                            number: "1",
                            icon: "camera.viewfinder",
                            title: "Upload a Screenshot",
                            description: "Take a screenshot of your conversation and upload it. Chad will analyze the context and give you the perfect response."
                        )

                        // Step 2
                        HowItWorksStep(
                            number: "2",
                            icon: "message.fill",
                            title: "Get a Pickup Line",
                            description: "Paste your conversation history and let Chad craft a witty, flirty opening line that keeps the conversation flowing."
                        )

                        // Step 3
                        HowItWorksStep(
                            number: "3",
                            icon: "bubble.left.and.bubble.right.fill",
                            title: "Chat with Chad",
                            description: "Ask Chad anything about dating, texting strategy, or how to handle tricky situations. Get real-time advice from your personal dating coach."
                        )

                        Divider()
                            .background(Color.white.opacity(0.3))
                            .padding(.vertical, 8)

                        Text("Pro Tip")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(ChadTheme.primary)

                        Text("The more context you provide, the better Chad's responses will be. Include the full conversation for the most personalized advice!")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.9))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, ChadTheme.screenPadding)
                }

                Spacer()
            }
        }
    }
}

// MARK: - How It Works Step Component

struct HowItWorksStep: View {
    let number: String
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // Number badge
            ZStack {
                Circle()
                    .fill(ChadTheme.primary)
                    .frame(width: 40, height: 40)

                Text(number)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundColor(ChadTheme.primary)

                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }

                Text(description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Chad Text with Outline Component

struct ChadTextWithOutline: View {
    let text: String

    var body: some View {
        ZStack {
            // White outline layer (8-point stroke)
            ZStack {
                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -2, y: -2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 2, y: -2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -2, y: 2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 2, y: 2)

                // Diagonal offsets for smoother outline
                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -1.5, y: 0)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 1.5, y: 0)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 0, y: -1.5)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 0, y: 1.5)
            }

            // Pink fill on top
            Text(text)
                .font(.system(size: 42, weight: .heavy, design: .default))
                .italic()
                .foregroundColor(ChadTheme.primary)
        }
    }
}

// MARK: - AI Text with White Outline Component

struct AITextWithOutline: View {
    let text: String

    var body: some View {
        ZStack {
            // White outline layer (8-point stroke)
            ZStack {
                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -2, y: -2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 2, y: -2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -2, y: 2)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 2, y: 2)

                // Diagonal offsets for smoother outline
                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: -1.5, y: 0)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 1.5, y: 0)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 0, y: -1.5)

                Text(text)
                    .font(.system(size: 42, weight: .heavy, design: .default))
                    .italic()
                    .foregroundColor(.white)
                    .offset(x: 0, y: 1.5)
            }

            // Black fill on top
            Text(text)
                .font(.system(size: 42, weight: .heavy, design: .default))
                .italic()
                .foregroundColor(.black)
        }
    }
}

// MARK: - Menu Button Component

struct MenuButton: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(ChadTheme.primary)
                    .frame(width: 30)

                Text(title)
                    .font(.body)
                    .foregroundColor(.white)

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        HomeView()
    }
}
