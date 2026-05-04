//
//  LuminaApp.swift
//  Lumina
//
//  Created by Janaaapp on 2026/5/4.
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - Edit State (Non-Destructive)

struct EditState {
    var brightness: Float = 0.0      // -1.0 to 1.0
    var contrast: Float = 1.0        // 0.0 to 4.0
    var saturation: Float = 1.0      // 0.0 to 2.0
    var exposure: Float = 0.0        // -2.0 to 2.0
    var highlights: Float = 0.0      // -1.0 to 1.0
    var shadows: Float = 0.0         // -1.0 to 1.0
    var temperature: Float = 6500    // 2000 to 12000 Kelvin
    var sharpness: Float = 0.0       // 0.0 to 2.0
    var vignette: Float = 0.0        // 0.0 to 2.0
    var noise: Float = 0.0           // 0.0 to 0.1

    static let `default` = EditState()

    var isModified: Bool {
        brightness != 0 || contrast != 1 || saturation != 1 ||
        exposure != 0 || highlights != 0 || shadows != 0 ||
        temperature != 6500 || sharpness != 0 || vignette != 0 || noise != 0
    }
}

// MARK: - Filter Preset

struct FilterPreset: Identifiable {
    let id = UUID()
    let name: String
    let icon: String
    let editState: EditState
    let colorMatrix: CIColorMatrix?

    struct CIColorMatrix {
        var rVector: CIVector
        var gVector: CIVector
        var bVector: CIVector
        var aVector: CIVector
        var biasVector: CIVector
    }
}

// MARK: - Photo Editor Model

@Observable
class PhotoEditorModel {
    var originalImage: UIImage?
    var processedImage: UIImage?
    var editState = EditState()
    var selectedPreset: UUID?
    var isProcessing = false
    var showBeforeAfter = false

    private let context = CIContext()

    // MARK: Presets
    let presets: [FilterPreset] = [
        FilterPreset(name: "Original", icon: "circle.slash", editState: .default, colorMatrix: nil),

        FilterPreset(name: "Vivid", icon: "sun.max.fill",
            editState: {
                var s = EditState()
                s.saturation = 1.5
                s.contrast = 1.15
                s.brightness = 0.05
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Noir", icon: "moon.fill",
            editState: {
                var s = EditState()
                s.saturation = 0
                s.contrast = 1.3
                s.brightness = -0.05
                s.vignette = 0.8
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Fade", icon: "circle.dotted",
            editState: {
                var s = EditState()
                s.contrast = 0.85
                s.brightness = 0.05
                s.saturation = 0.8
                s.shadows = 0.2
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Chrome", icon: "camera.filters",
            editState: {
                var s = EditState()
                s.saturation = 1.3
                s.contrast = 1.2
                s.highlights = -0.2
                s.shadows = 0.3
                s.temperature = 5800
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Golden", icon: "sun.haze.fill",
            editState: {
                var s = EditState()
                s.temperature = 4500
                s.saturation = 1.2
                s.exposure = 0.3
                s.shadows = 0.1
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Matte", icon: "square.fill",
            editState: {
                var s = EditState()
                s.contrast = 0.9
                s.saturation = 0.85
                s.shadows = 0.3
                s.highlights = -0.15
                return s
            }(), colorMatrix: nil),

        FilterPreset(name: "Cool", icon: "snowflake",
            editState: {
                var s = EditState()
                s.temperature = 8000
                s.saturation = 1.1
                s.contrast = 1.05
                return s
            }(), colorMatrix: nil),

        FilterPreset(
            name: "Retro", icon: "clock.fill",
            editState: {
                var s = EditState()
                s.saturation = 0.7
                s.contrast = 1.1
                s.brightness = -0.03
                s.noise = 0.04
                s.vignette = 0.6
                return s
            }(),
            colorMatrix: FilterPreset.CIColorMatrix(
                rVector: CIVector(x: 1.1, y: 0, z: 0, w: 0),
                gVector: CIVector(x: 0, y: 0.95, z: 0, w: 0),
                bVector: CIVector(x: 0, y: 0, z: 0.8, w: 0),
                aVector: CIVector(x: 0, y: 0, z: 0, w: 1),
                biasVector: CIVector(x: 0.05, y: 0.03, z: 0, w: 0)
            )
        ),
    ]

    // MARK: Apply Edits

    func applyEdits() {
        guard let original = originalImage,
              let cgImage = original.cgImage else { return }

        isProcessing = true

        Task.detached { [editState, context, weak self] in
            guard let self = self else { return }

            var ciImage = CIImage(cgImage: cgImage)

            // 1. Exposure
            if editState.exposure != 0 {
                let filter = CIFilter.exposureAdjust()
                filter.inputImage = ciImage
                filter.ev = editState.exposure
                ciImage = filter.outputImage ?? ciImage
            }

            // 2. Color Controls (brightness, contrast, saturation)
            let colorFilter = CIFilter.colorControls()
            colorFilter.inputImage = ciImage
            colorFilter.brightness = editState.brightness
            colorFilter.contrast = editState.contrast
            colorFilter.saturation = editState.saturation
            ciImage = colorFilter.outputImage ?? ciImage

            // 3. Temperature
            if editState.temperature != 6500 {
                let tempFilter = CIFilter.temperatureAndTint()
                tempFilter.inputImage = ciImage
                tempFilter.neutral = CIVector(x: CGFloat(editState.temperature), y: 0)
                tempFilter.targetNeutral = CIVector(x: 6500, y: 0)
                ciImage = tempFilter.outputImage ?? ciImage
            }

            // 4. Highlight & Shadow
            if editState.highlights != 0 || editState.shadows != 0 {
                let hsFilter = CIFilter.highlightShadowAdjust()
                hsFilter.inputImage = ciImage
                hsFilter.highlightAmount = editState.highlights
                hsFilter.shadowAmount = editState.shadows
                ciImage = hsFilter.outputImage ?? ciImage
            }

            // 5. Sharpness
            if editState.sharpness > 0 {
                let sharpenFilter = CIFilter.unsharpMask()
                sharpenFilter.inputImage = ciImage
                sharpenFilter.radius = 2.5
                sharpenFilter.intensity = editState.sharpness
                ciImage = sharpenFilter.outputImage ?? ciImage
            }

            // 6. Noise (grain)
            if editState.noise > 0 {
                let noiseFilter = CIFilter.randomGenerator()
                if let noiseImage = noiseFilter.outputImage {
                    let cropped = noiseImage.cropped(to: ciImage.extent)
                    let blendFilter = CIFilter(name: "CIMultiplyBlendMode")
                    blendFilter?.setValue(cropped, forKey: kCIInputImageKey)
                    blendFilter?.setValue(ciImage, forKey: kCIInputBackgroundImageKey)
                    // Simple luminosity noise using colorMatrix
                    let noiseColorFilter = CIFilter.colorMatrix()
                    noiseColorFilter.inputImage = cropped
                    let intensity = CGFloat(editState.noise)
                    noiseColorFilter.rVector = CIVector(x: intensity, y: 0, z: 0, w: 0)
                    noiseColorFilter.gVector = CIVector(x: 0, y: intensity, z: 0, w: 0)
                    noiseColorFilter.bVector = CIVector(x: 0, y: 0, z: intensity, w: 0)
                    noiseColorFilter.aVector = CIVector(x: 0, y: 0, z: 0, w: 0)

                    if let noiseOutput = noiseColorFilter.outputImage {
                        let addFilter = CIFilter(name: "CIAdditionCompositing")
                        addFilter?.setValue(noiseOutput, forKey: kCIInputImageKey)
                        addFilter?.setValue(ciImage, forKey: kCIInputBackgroundImageKey)
                        ciImage = addFilter?.outputImage?.cropped(to: ciImage.extent) ?? ciImage
                    }
                }
            }

            // 7. Vignette
            if editState.vignette > 0 {
                let vigFilter = CIFilter.vignette()
                vigFilter.inputImage = ciImage
                vigFilter.intensity = editState.vignette
                vigFilter.radius = 1.5
                ciImage = vigFilter.outputImage ?? ciImage
            }

            // Render
            let result: UIImage = {
                if let cgOut = context.createCGImage(ciImage, from: ciImage.extent) {
                    return UIImage(cgImage: cgOut, scale: original.scale, orientation: original.imageOrientation)
                }
                return original
            }()

            await MainActor.run {
                self.processedImage = result
                self.isProcessing = false
            }
        }
    }

    func applyPreset(_ preset: FilterPreset) {
        selectedPreset = preset.id
        editState = preset.editState
        applyEdits()
    }

    func resetEdits() {
        editState = .default
        selectedPreset = presets.first?.id
        processedImage = originalImage
    }

    func loadImage(_ image: UIImage) {
        originalImage = image
        processedImage = image
        editState = .default
        selectedPreset = presets.first?.id
    }

    var displayedImage: UIImage? {
        showBeforeAfter ? originalImage : processedImage
    }
}
