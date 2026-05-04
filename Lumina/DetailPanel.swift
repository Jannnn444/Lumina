//
//  LuminaApp.swift
//  Lumina
//
//  Created by Janaaapp on 2026/5/4.
//

import SwiftUI

struct DetailPanel: View {
    @Bindable var model: PhotoEditorModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {

                // Section header
                sectionHeader("Sharpening")

                EditSlider(
                    label: "Sharpness",
                    icon: "sparkle",
                    value: Binding(
                        get: { Double(model.editState.sharpness) },
                        set: { model.editState.sharpness = Float($0); model.applyEdits() }
                    ),
                    range: 0...2,
                    defaultValue: 0,
                    formatValue: { String(format: "%.2f", $0) }
                )

                sectionHeader("Optics")

                EditSlider(
                    label: "Vignette",
                    icon: "circle.dashed",
                    value: Binding(
                        get: { Double(model.editState.vignette) },
                        set: { model.editState.vignette = Float($0); model.applyEdits() }
                    ),
                    range: 0...2,
                    defaultValue: 0,
                    formatValue: { String(format: "%.2f", $0) }
                )

                sectionHeader("Grain")

                EditSlider(
                    label: "Noise",
                    icon: "film.stack",
                    value: Binding(
                        get: { Double(model.editState.noise) },
                        set: { model.editState.noise = Float($0); model.applyEdits() }
                    ),
                    range: 0...0.12,
                    defaultValue: 0,
                    formatValue: { String(format: "%.3f", $0) }
                )

                // Info note
                HStack {
                    Image(systemName: "info.circle")
                        .font(.system(size: 11))
                    Text("Hold the photo to compare before/after")
                        .font(.system(size: 11))
                }
                .foregroundColor(.white.opacity(0.25))
                .padding(.top, 16)
                .padding(.horizontal, 20)
            }
            .padding(.vertical, 8)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .kerning(2)
                .foregroundColor(.white.opacity(0.3))
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }
}
