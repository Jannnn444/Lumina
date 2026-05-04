//
//  LuminaApp.swift
//  Lumina
//
//  Created by Janaaapp on 2026/5/4.
//

import SwiftUI

struct AdjustPanel: View {
    @Bindable var model: PhotoEditorModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                EditSlider(
                    label: "Exposure",
                    icon: "sun.max",
                    value: Binding(
                        get: { Double(model.editState.exposure) },
                        set: { model.editState.exposure = Float($0); model.applyEdits() }
                    ),
                    range: -2...2,
                    defaultValue: 0,
                    formatValue: { String(format: "%+.1f", $0) }
                )

                EditSlider(
                    label: "Brightness",
                    icon: "circle.lefthalf.filled",
                    value: Binding(
                        get: { Double(model.editState.brightness) },
                        set: { model.editState.brightness = Float($0); model.applyEdits() }
                    ),
                    range: -1...1,
                    defaultValue: 0,
                    formatValue: { String(format: "%+.2f", $0) }
                )

                EditSlider(
                    label: "Contrast",
                    icon: "circle.bottomhalf.filled",
                    value: Binding(
                        get: { Double(model.editState.contrast) },
                        set: { model.editState.contrast = Float($0); model.applyEdits() }
                    ),
                    range: 0.5...2,
                    defaultValue: 1,
                    formatValue: { String(format: "%.2f", $0) }
                )

                EditSlider(
                    label: "Saturation",
                    icon: "paintpalette",
                    value: Binding(
                        get: { Double(model.editState.saturation) },
                        set: { model.editState.saturation = Float($0); model.applyEdits() }
                    ),
                    range: 0...2,
                    defaultValue: 1,
                    formatValue: { String(format: "%.2f", $0) }
                )

                EditSlider(
                    label: "Temperature",
                    icon: "thermometer.medium",
                    value: Binding(
                        get: { Double(model.editState.temperature) },
                        set: { model.editState.temperature = Float($0); model.applyEdits() }
                    ),
                    range: 2000...12000,
                    defaultValue: 6500,
                    formatValue: { String(format: "%.0fK", $0) }
                )

                EditSlider(
                    label: "Highlights",
                    icon: "sun.haze",
                    value: Binding(
                        get: { Double(model.editState.highlights) },
                        set: { model.editState.highlights = Float($0); model.applyEdits() }
                    ),
                    range: -1...1,
                    defaultValue: 0,
                    formatValue: { String(format: "%+.2f", $0) }
                )

                EditSlider(
                    label: "Shadows",
                    icon: "shadow",
                    value: Binding(
                        get: { Double(model.editState.shadows) },
                        set: { model.editState.shadows = Float($0); model.applyEdits() }
                    ),
                    range: -1...1,
                    defaultValue: 0,
                    formatValue: { String(format: "%+.2f", $0) }
                )
            }
            .padding(.vertical, 8)
        }
    }
}

// MARK: - Edit Slider

struct EditSlider: View {
    let label: String
    let icon: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let defaultValue: Double
    let formatValue: (Double) -> String

    var isModified: Bool { abs(value - defaultValue) > 0.01 }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(isModified ? Color(hex: "#A8FF78") : .white.opacity(0.4))
                .frame(width: 20)

            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(isModified ? .white : .white.opacity(0.6))
                .frame(width: 90, alignment: .leading)

            Slider(value: $value, in: range)
                .tint(Color(hex: "#A8FF78"))

            Text(formatValue(value))
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(isModified ? Color(hex: "#A8FF78") : .white.opacity(0.3))
                .frame(width: 48, alignment: .trailing)

            // Reset dot
            Button {
                withAnimation(.spring(response: 0.3)) {
                    value = defaultValue
                }
            } label: {
                Circle()
                    .fill(isModified ? Color(hex: "#A8FF78") : Color.white.opacity(0.15))
                    .frame(width: 7, height: 7)
            }
            .disabled(!isModified)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            isModified ? Color(hex: "#A8FF78").opacity(0.04) : Color.clear
        )
    }
}
