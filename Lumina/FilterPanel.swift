//
//  LuminaApp.swift
//  Lumina
//
//  Created by Janaaapp on 2026/5/4.
//

import SwiftUI

struct FilterPanel: View {
    @Bindable var model: PhotoEditorModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(model.presets) { preset in
                    FilterThumbnailView(
                        preset: preset,
                        isSelected: model.selectedPreset == preset.id,
                        sourceImage: model.originalImage
                    ) {
                        withAnimation(.spring(response: 0.35)) {
                            model.applyPreset(preset)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Filter Thumbnail

struct FilterThumbnailView: View {
    let preset: FilterPreset
    let isSelected: Bool
    let sourceImage: UIImage?
    let onTap: () -> Void

    @State private var thumbnail: UIImage?

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.05))
                        .frame(width: 72, height: 72)

                    if let thumb = thumbnail {
                        Image(uiImage: thumb)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 72, height: 72)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    } else {
                        Image(systemName: preset.icon)
                            .font(.system(size: 22))
                            .foregroundColor(.white.opacity(0.3))
                    }

                    if isSelected {
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color(hex: "#A8FF78"), lineWidth: 2.5)
                            .frame(width: 72, height: 72)
                    }
                }

                Text(preset.name)
                    .font(.system(size: 11, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? Color(hex: "#A8FF78") : .white.opacity(0.5))
            }
        }
        .buttonStyle(.plain)
        .onAppear {
            generateThumbnail()
        }
    }

    private func generateThumbnail() {
        guard let source = sourceImage else { return }
        Task.detached {
            let thumb = applyPresetToImage(source)
            await MainActor.run { thumbnail = thumb }
        }
    }

    private func applyPresetToImage(_ image: UIImage) -> UIImage {
        guard let cgImage = image.cgImage else { return image }

        // Scale down for thumbnail
        let scale = 80.0 / max(Double(cgImage.width), Double(cgImage.height))
        let smallSize = CGSize(width: Double(cgImage.width) * scale,
                               height: Double(cgImage.height) * scale)
        let renderer = UIGraphicsImageRenderer(size: smallSize)
        let small = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: smallSize)) }

        guard let smallCG = small.cgImage else { return small }

        let context = CIContext()
        var ciImage = CIImage(cgImage: smallCG)
        let state = preset.editState

        // Quick apply key adjustments for preview
        let colorFilter = CIFilter.colorControls()
        colorFilter.inputImage = ciImage
        colorFilter.brightness = state.brightness
        colorFilter.contrast = state.contrast
        colorFilter.saturation = state.saturation
        ciImage = colorFilter.outputImage ?? ciImage

        if state.exposure != 0 {
            let expFilter = CIFilter.exposureAdjust()
            expFilter.inputImage = ciImage
            expFilter.ev = state.exposure
            ciImage = expFilter.outputImage ?? ciImage
        }

        if state.vignette > 0 {
            let vigFilter = CIFilter.vignette()
            vigFilter.inputImage = ciImage
            vigFilter.intensity = state.vignette
            vigFilter.radius = 1.5
            ciImage = vigFilter.outputImage ?? ciImage
        }

        if let out = context.createCGImage(ciImage, from: ciImage.extent) {
            return UIImage(cgImage: out)
        }
        return small
    }
}

import CoreImage
import CoreImage.CIFilterBuiltins
