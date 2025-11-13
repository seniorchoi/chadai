//
//  Theme.swift
//  chadaiFrontend
//
//  Chad AI theme configuration: colors, gradients, and styles.
//

import SwiftUI

/// Chad AI color scheme and styling
struct ChadTheme {
    // MARK: - Colors

    /// Primary pink/red color for buttons and accents (#FF4F6E)
    static let primary = Color(red: 255/255, green: 79/255, blue: 110/255)

    /// Darker charcoal gray for gradient top (#1A1A1A)
    static let darkGray = Color(red: 26/255, green: 26/255, blue: 26/255)

    /// Light gray for gradient bottom (#E0E0E0)
    static let lightGray = Color(red: 224/255, green: 224/255, blue: 224/255)

    /// Background gradient (vertical: dark to light)
    static let backgroundGradient = LinearGradient(
        colors: [darkGray, lightGray],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Text Styles

    /// Large title for "Chad" with pink outline
    static let chadLogoTitle: Font = .system(size: 32, weight: .bold, design: .default).italic()

    /// AI logo text
    static let aiLogoTitle: Font = .system(size: 32, weight: .bold, design: .default).italic()

    /// Button title text
    static let buttonTitle: Font = .system(size: 18, weight: .bold, design: .default)

    /// Button subtitle text
    static let buttonSubtitle: Font = .system(size: 13, weight: .regular, design: .default)

    // MARK: - Spacing

    static let logoToButtonSpacing: CGFloat = 24
    static let buttonSpacing: CGFloat = 16
    static let screenPadding: CGFloat = 24
    static let buttonCornerRadius: CGFloat = 20

    // MARK: - Button Styles

    struct PrimaryButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: ChadTheme.buttonCornerRadius)
                        .fill(ChadTheme.primary)
                        .opacity(configuration.isPressed ? 0.8 : 1.0)
                )
                .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        }
    }

    struct SecondaryButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.white, lineWidth: 2)
                        .opacity(configuration.isPressed ? 0.6 : 1.0)
                )
                .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        }
    }
}

// MARK: - Custom View Modifiers

extension View {
    /// Apply Chad AI background gradient
    func chadBackground() -> some View {
        self.background(ChadTheme.backgroundGradient.ignoresSafeArea())
    }

    /// Apply primary button style
    func chadPrimaryButton() -> some View {
        self.buttonStyle(ChadTheme.PrimaryButtonStyle())
    }

    /// Apply secondary button style
    func chadSecondaryButton() -> some View {
        self.buttonStyle(ChadTheme.SecondaryButtonStyle())
    }
}

// MARK: - Reusable Components

/// Main action button with icon, title, and subtitle
struct ChadActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(.black)
                    .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .default))
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(ChadTheme.buttonSubtitle)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                }
                .frame(height: 44, alignment: .leading)

                Spacer()
            }
            .padding(.horizontal, 20)
        }
        .chadPrimaryButton()
    }
}

/// Chat bubble for displaying AI responses
struct ChatBubble: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 18, weight: .medium))
            .foregroundColor(.white)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(ChadTheme.primary)
            )
            .padding(.horizontal, ChadTheme.screenPadding)
    }
}
