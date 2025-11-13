//
//  NeonScanAnimation.swift
//  chadaiFrontend
//
//  Animated neon scanning effect for screenshot loading.
//

import SwiftUI

struct NeonScanAnimation: View {
    let image: UIImage
    let isActive: Bool

    @State private var scanPosition: CGFloat = 0
    @State private var isAnimating = false

    var body: some View {
        GeometryReader { geometry in
            let dimensions = calculatedDimensions(for: geometry)

            ZStack {
                // Screenshot background
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()

                // Scanning neon line
                if isActive {
                    Rectangle()
                        .fill(Color(red: 0, green: 0.9, blue: 1))  // Bright cyan
                        .frame(width: dimensions.width, height: 4)
                        .blur(radius: 2)
                        .shadow(color: Color(red: 0, green: 0.9, blue: 1).opacity(0.6), radius: 6)
                        .offset(y: scanPosition)
                        .opacity(isActive ? 1 : 0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                if isActive {
                    startScanning(height: dimensions.height)
                }
            }
            .onChange(of: isActive) { active in
                if active {
                    startScanning(height: dimensions.height)
                } else {
                    isAnimating = false
                }
            }
        }
    }

    private func calculatedDimensions(for geometry: GeometryProxy) -> (width: CGFloat, height: CGFloat) {
        let imageAspect = image.size.width / image.size.height
        let containerAspect = geometry.size.width / geometry.size.height

        if imageAspect > containerAspect {
            // Image is wider - fills container width
            let width = geometry.size.width
            let height = geometry.size.width / imageAspect
            return (width, height)
        } else {
            // Image is taller - fills container height
            let height = geometry.size.height
            let width = geometry.size.height * imageAspect
            return (width, height)
        }
    }

    private func startScanning(height: CGFloat) {
        guard !isAnimating else { return }
        isAnimating = true
        scanPosition = -height / 2

        // Stronger easeOut: noticeable deceleration
        withAnimation(
            .timingCurve(0.2, 0.7, 0.2, 0.8, duration: 1.6)
            .repeatForever(autoreverses: true)
        ) {
            scanPosition = height / 2
        }
    }
}

// MARK: - Preview

#Preview {
    if let sampleImage = UIImage(systemName: "photo") {
        NeonScanAnimation(image: sampleImage, isActive: true)
            .frame(height: 400)
            .chadBackground()
    }
}
