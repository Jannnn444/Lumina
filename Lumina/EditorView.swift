//
//  LuminaApp.swift
//  Lumina
//
//  Created by Janaaapp on 2026/5/4.
//

import SwiftUI

// MARK: - Editor Tab

enum EditorTab: String, CaseIterable {
    case filters = "Filters"
    case adjust = "Adjust"
    case detail = "Detail"

    var icon: String {
        switch self {
        case .filters: return "camera.filters"
        case .adjust: return "slider.horizontal.3"
        case .detail: return "sparkles"
        }
    }
}

// MARK: - Editor View

struct EditorView: View {
    @Bindable var model: PhotoEditorModel
    let onBack: () -> Void

    @State private var selectedTab: EditorTab = .filters
    @State private var showShareSheet = false
    @State private var exportedImage: UIImage?

    var body: some View {
        ZStack {
            Color(hex: "#0D0D0D").ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Bar
                topBar

                // Photo Canvas
                photoCanvas

                // Tab Selector
                tabSelector
                    .padding(.top, 12)

                // Editor Panel
                Group {
                    switch selectedTab {
                    case .filters:
                        FilterPanel(model: model)
                    case .adjust:
                        AdjustPanel(model: model)
                    case .detail:
                        DetailPanel(model: model)
                    }
                }
                .frame(height: 200)
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.2), value: selectedTab)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let img = exportedImage {
                ShareSheet(image: img)
            }
        }
    }

    // MARK: Top Bar

    private var topBar: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Library")
                        .font(.system(size: 15))
                }
                .foregroundColor(Color(hex: "#A8FF78"))
            }

            Spacer()

            Text("LUMINA")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .kerning(4)
                .foregroundColor(.white.opacity(0.5))

            Spacer()

            HStack(spacing: 16) {
                // Reset
                if model.editState.isModified {
                    Button {
                        withAnimation { model.resetEdits() }
                    } label: {
                        Text("Reset")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }

                // Export
                Button {
                    exportedImage = model.processedImage
                    showShareSheet = true
                } label: {
                    Text("Export")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 7)
                        .background(Color(hex: "#A8FF78"))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: Photo Canvas

    private var photoCanvas: some View {
        GeometryReader { geo in
            ZStack {
                // Checkerboard background
                CheckerboardView()
                    .opacity(0.15)

                if let image = model.displayedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                }

                // Processing indicator
                if model.isProcessing {
                    Color.black.opacity(0.4)
                    ProgressView()
                        .tint(Color(hex: "#A8FF78"))
                        .scaleEffect(1.3)
                }

                // Before/After label
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        if model.showBeforeAfter {
                            Text("BEFORE")
                                .font(.system(size: 11, weight: .bold))
                                .kerning(2)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 5)
                                .background(Color.black.opacity(0.6))
                                .clipShape(Capsule())
                                .padding(.trailing, 12)
                                .padding(.bottom, 12)
                        }
                    }
                }
            }
        }
        .frame(maxHeight: 340)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
        .onLongPressGesture(minimumDuration: 0.1, perform: {}) // needed for press tracking
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in model.showBeforeAfter = true }
                .onEnded { _ in model.showBeforeAfter = false }
        )
    }

    // MARK: Tab Selector

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(EditorTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16, weight: selectedTab == tab ? .semibold : .regular))
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? Color(hex: "#A8FF78") : .white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
            }
        }
        .padding(.horizontal, 16)
        .overlay(
            Rectangle()
                .fill(Color.white.opacity(0.08))
                .frame(height: 1),
            alignment: .top
        )
    }
}

// MARK: - Checkerboard View

struct CheckerboardView: View {
    let tileSize: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let cols = Int(size.width / tileSize) + 1
                let rows = Int(size.height / tileSize) + 1
                for row in 0...rows {
                    for col in 0...cols {
                        if (row + col) % 2 == 0 {
                            let rect = CGRect(x: CGFloat(col) * tileSize,
                                             y: CGFloat(row) * tileSize,
                                             width: tileSize, height: tileSize)
                            context.fill(Path(rect), with: .color(.white))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let image: UIImage

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [image], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
