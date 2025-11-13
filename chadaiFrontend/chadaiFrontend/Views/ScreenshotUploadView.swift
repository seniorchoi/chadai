//
//  ScreenshotUploadView.swift
//  chadaiFrontend
//
//  Screen for uploading screenshot and getting Chad's advice.
//

import SwiftUI
import PhotosUI

struct ScreenshotUploadView: View {
    @StateObject private var viewModel = UploadViewModel()
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            // Background gradient
            ChadTheme.backgroundGradient
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Header (only show when no image selected)
                if viewModel.selectedImage == nil {
                    Text("Upload Screenshot")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    Text("Select a screenshot of your conversation")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, ChadTheme.screenPadding)

                    Spacer()
                        .frame(height: 20)
                }

                // Image preview or placeholder
                if let image = viewModel.selectedImage {
                    ZStack {
                        if viewModel.isLoading {
                            // Neon scan animation overlay
                            NeonScanAnimation(image: image, isActive: true)
                                .frame(maxHeight: 550)
                                .cornerRadius(12)
                                .shadow(radius: 8)
                                .transition(.opacity)
                        } else {
                            // Regular image preview
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 550)
                                .cornerRadius(12)
                                .shadow(radius: 8)
                                .transition(.opacity)
                        }
                    }
                    .padding(.top, 20)
                    .padding(.horizontal, ChadTheme.screenPadding)
                    .animation(.easeInOut(duration: 0.3), value: viewModel.isLoading)
                } else {
                    // Placeholder
                    VStack(spacing: 16) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.5))

                        Text("No image selected")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(height: 300)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                    )
                    .padding(.horizontal, ChadTheme.screenPadding)
                }

                Spacer()

                // Buttons
                VStack(spacing: 16) {
                    // Select Photo button
                    Button(action: { viewModel.showImagePicker = true }) {
                        HStack {
                            Image(systemName: "photo.on.rectangle")
                                .font(.system(size: 20))
                            Text("Select Photo")
                                .font(ChadTheme.buttonTitle)
                        }
                        .foregroundColor(.white)
                    }
                    .chadSecondaryButton()
                    .padding(.horizontal, ChadTheme.screenPadding)

                    // Generate button (only if image selected)
                    if viewModel.selectedImage != nil {
                        Button(action: { viewModel.generateResponse() }) {
                            HStack {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 20))
                                Text(viewModel.isLoading ? "Analyzing..." : "Generate Pickup Line")
                                    .font(ChadTheme.buttonTitle)
                            }
                            .foregroundColor(.white)
                            .opacity(viewModel.isLoading ? 0.6 : 1.0)
                        }
                        .chadPrimaryButton()
                        .padding(.horizontal, ChadTheme.screenPadding)
                        .disabled(viewModel.isLoading)
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.showImagePicker) {
            ImagePicker(image: $viewModel.selectedImage)
        }
        .navigationDestination(isPresented: $viewModel.navigateToResponse) {
            if let response = viewModel.response {
                ResponseView(
                    response: response,
                    extractedText: viewModel.extractedText,
                    sourceType: .screenshot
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

// MARK: - Image Picker

struct ImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1

        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()

            guard let provider = results.first?.itemProvider else { return }

            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        ScreenshotUploadView()
    }
}
