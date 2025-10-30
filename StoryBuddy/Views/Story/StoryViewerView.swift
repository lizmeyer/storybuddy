//
//  StoryViewerView.swift
//  StoryBuddy
//
//  View completed story with illustrations
//

import SwiftUI
import PDFKit

struct StoryViewerView: View {
    let story: Story
    @StateObject private var ttsService = TTSService()
    @State private var isGeneratingPDF = false
    @State private var pdfURL: URL?
    @State private var showShareSheet = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    if let title = story.title {
                        Text(title)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.primary)
                    }

                    if let author = story.authorName {
                        Text("By \(author)")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }

                    Divider()
                        .padding(.vertical, 8)
                }
                .padding(.horizontal)

                // Story content by sections
                ForEach(story.sections.sorted(by: { $0.order < $1.order })) { section in
                    if section.isComplete {
                        SectionContentView(section: section)
                    }
                }

                // Action buttons
                VStack(spacing: 16) {
                    Button(action: readAloud) {
                        HStack {
                            Image(systemName: ttsService.isSpeaking ? "speaker.wave.3.fill" : "book.fill")
                            Text(ttsService.isSpeaking ? "Stop Reading" : "Read Story Aloud")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(15)
                    }

                    Button(action: exportPDF) {
                        HStack {
                            if isGeneratingPDF {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "square.and.arrow.up")
                                Text("Export as PDF")
                            }
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .cornerRadius(15)
                    }
                    .disabled(isGeneratingPDF)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = pdfURL {
                ShareSheet(items: [url])
            }
        }
    }

    // MARK: - Actions
    private func readAloud() {
        if ttsService.isSpeaking {
            ttsService.stop()
        } else {
            let narrative = story.compileNarrative()
            ttsService.speak(narrative, rate: 0.5)
        }
    }

    private func exportPDF() {
        isGeneratingPDF = true

        DispatchQueue.global(qos: .userInitiated).async {
            let pdfService = PDFService()

            // Load images
            var images: [UUID: UIImage] = [:]
            for section in story.sections {
                for (cardId, response) in section.responses {
                    if let imagePath = response.finalImagePath,
                       let image = CoreDataManager.shared.loadImage(fromPath: imagePath) {
                        images[cardId] = image
                    }
                }
            }

            if let pdfDocument = pdfService.generatePDF(for: story, images: images),
               let url = pdfService.sharePDF(pdfDocument) {
                DispatchQueue.main.async {
                    pdfURL = url
                    isGeneratingPDF = false
                    showShareSheet = true
                }
            } else {
                DispatchQueue.main.async {
                    isGeneratingPDF = false
                }
            }
        }
    }
}

// MARK: - Section Content View
struct SectionContentView: View {
    let section: Section

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack {
                Text(section.type.emoji)
                    .font(.title)
                Text(section.type.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
            }
            .padding(.horizontal)

            // Section responses
            ForEach(section.cards.sorted(by: { $0.order < $1.order })) { card in
                if let response = section.responses[card.id], response.isComplete {
                    ResponseContentView(response: response)
                }
            }
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Response Content View
struct ResponseContentView: View {
    let response: Response

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Text content
            if let text = response.textContent, !text.isEmpty {
                Text(text)
                    .font(.body)
                    .foregroundColor(.primary)
                    .padding()
                    .background(Color.gray.opacity(0.05))
                    .cornerRadius(10)
                    .padding(.horizontal)
            }

            // Image content
            if let imagePath = response.finalImagePath,
               let image = CoreDataManager.shared.loadImage(fromPath: imagePath) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 300)
                    .cornerRadius(10)
                    .shadow(radius: 5)
                    .padding(.horizontal)
            }
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - Preview
struct StoryViewerView_Previews: PreviewProvider {
    static var previews: some View {
        StoryViewerView(story: Story.createNew())
    }
}
