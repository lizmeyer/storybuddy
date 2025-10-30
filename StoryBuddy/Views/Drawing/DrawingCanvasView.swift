//
//  DrawingCanvasView.swift
//  StoryBuddy
//
//  Drawing canvas using PencilKit
//

import SwiftUI
import PencilKit

struct DrawingCanvasView: View {
    let prompt: String
    var onComplete: (UIImage, UIImage?, DrawingVersion) -> Void

    @Environment(\.dismiss) var dismiss
    @State private var canvasView = PKCanvasView()
    @State private var isShowingEnhancement = false
    @State private var originalImage: UIImage?
    @State private var enhancedImage: UIImage?
    @State private var isEnhancing = false

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Prompt
                Text(prompt)
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.1))

                // Canvas
                CanvasViewRepresentable(canvasView: $canvasView)
                    .border(Color.gray.opacity(0.3), width: 1)

                // Tools
                HStack(spacing: 20) {
                    Button(action: clearCanvas) {
                        Label("Clear", systemImage: "trash")
                            .foregroundColor(.red)
                    }

                    Spacer()

                    Button(action: undo) {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                    }
                    .disabled(!canvasView.drawing.bounds.isEmpty == false)

                    Spacer()

                    Button(action: saveDrawing) {
                        Label("Save", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                    .disabled(canvasView.drawing.bounds.isEmpty)
                }
                .padding()
                .background(Color.white)
            }
            .navigationTitle("Draw")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $isShowingEnhancement) {
                EnhancementChoiceView(
                    originalImage: originalImage,
                    enhancedImage: enhancedImage,
                    isEnhancing: $isEnhancing,
                    onSelect: handleVersionSelection
                )
            }
        }
    }

    // MARK: - Actions
    private func clearCanvas() {
        canvasView.drawing = PKDrawing()
    }

    private func undo() {
        // PencilKit doesn't have built-in undo, but we can use the undo manager
        if let undoManager = canvasView.undoManager {
            undoManager.undo()
        }
    }

    private func saveDrawing() {
        // Convert drawing to image
        let image = canvasView.drawing.image(
            from: canvasView.drawing.bounds,
            scale: 2.0
        )

        originalImage = image

        // For MVP, just save the original
        // In full implementation, offer AI enhancement
        isShowingEnhancement = true
    }

    private func handleVersionSelection(_ version: DrawingVersion) {
        guard let original = originalImage else { return }

        switch version {
        case .original:
            onComplete(original, nil, .original)
        case .enhanced:
            if let enhanced = enhancedImage {
                onComplete(original, enhanced, .enhanced)
            } else {
                onComplete(original, nil, .original)
            }
        case .both:
            onComplete(original, enhancedImage, .both)
        }

        dismiss()
    }
}

// MARK: - Canvas Representable
struct CanvasViewRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 3)
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // No updates needed
    }
}

// MARK: - Enhancement Choice View
struct EnhancementChoiceView: View {
    let originalImage: UIImage?
    let enhancedImage: UIImage?
    @Binding var isEnhancing: Bool
    var onSelect: (DrawingVersion) -> Void

    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Your drawing looks great!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .padding()

                // Show original
                if let image = originalImage {
                    VStack(spacing: 12) {
                        Text("Your Drawing")
                            .font(.headline)

                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .border(Color.gray.opacity(0.3), width: 1)

                        Button(action: { selectVersion(.original) }) {
                            Text("Use This Version")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                        .padding(.horizontal)
                    }
                }

                // Enhancement option (for future)
                Text("Want to see an AI-enhanced version?")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.top)

                Button(action: { selectVersion(.original) }) {
                    Text("Maybe Next Time")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Choose Version")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func selectVersion(_ version: DrawingVersion) {
        onSelect(version)
        dismiss()
    }
}

// MARK: - Preview
struct DrawingCanvasView_Previews: PreviewProvider {
    static var previews: some View {
        DrawingCanvasView(
            prompt: "Draw your character",
            onComplete: { _, _, _ in }
        )
    }
}
