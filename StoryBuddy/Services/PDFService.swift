//
//  PDFService.swift
//  StoryBuddy
//
//  PDF generation service using PDFKit
//

import Foundation
import PDFKit
import UIKit

class PDFService {

    // MARK: - PDF Generation
    /// Generate a PDF from a completed story
    func generatePDF(for story: Story, images: [UUID: UIImage] = [:]) -> PDFDocument? {
        // Create PDF metadata
        let pdfMetadata = [
            kCGPDFContextCreator: "StoryBuddy",
            kCGPDFContextAuthor: story.authorName ?? "Young Author",
            kCGPDFContextTitle: story.title ?? "My Story"
        ]

        // Set up PDF format
        let pageWidth: CGFloat = 612.0  // 8.5 inches
        let pageHeight: CGFloat = 792.0  // 11 inches
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let margin: CGFloat = 50

        // Create PDF data
        let pdfData = NSMutableData()

        UIGraphicsBeginPDFContextToData(pdfData, pageRect, pdfMetadata as [String: Any])

        // Title Page
        createTitlePage(story: story, pageRect: pageRect, margin: margin)

        // Story Content Pages
        createContentPages(story: story, images: images, pageRect: pageRect, margin: margin)

        UIGraphicsEndPDFContext()

        // Convert to PDFDocument
        return PDFDocument(data: pdfData as Data)
    }

    // MARK: - Save PDF
    func savePDF(_ pdfDocument: PDFDocument, filename: String) -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let pdfPath = documentsPath.appendingPathComponent(filename)

        if pdfDocument.write(to: pdfPath) {
            return pdfPath
        }

        return nil
    }

    // MARK: - Private Helper Methods
    private func createTitlePage(story: Story, pageRect: CGRect, margin: CGFloat) {
        UIGraphicsBeginPDFPage()

        let context = UIGraphicsGetCurrentContext()!

        // Background color (light, warm color)
        context.setFillColor(UIColor(red: 1.0, green: 0.98, blue: 0.94, alpha: 1.0).cgColor)
        context.fill(pageRect)

        // Title
        let titleText = story.title ?? "My Story"
        let titleFont = UIFont.boldSystemFont(ofSize: 36)
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: titleFont,
            .foregroundColor: UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1.0)
        ]

        let titleSize = titleText.size(withAttributes: titleAttributes)
        let titleRect = CGRect(
            x: margin,
            y: pageRect.height / 3,
            width: pageRect.width - (margin * 2),
            height: titleSize.height
        )

        titleText.draw(in: titleRect, withAttributes: titleAttributes)

        // Author
        if let author = story.authorName {
            let authorText = "By \(author)"
            let authorFont = UIFont.systemFont(ofSize: 24)
            let authorAttributes: [NSAttributedString.Key: Any] = [
                .font: authorFont,
                .foregroundColor: UIColor.darkGray
            ]

            let authorRect = CGRect(
                x: margin,
                y: titleRect.maxY + 20,
                width: pageRect.width - (margin * 2),
                height: 30
            )

            authorText.draw(in: authorRect, withAttributes: authorAttributes)
        }

        // Date
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dateText = dateFormatter.string(from: story.completedAt ?? Date())

        let dateFont = UIFont.systemFont(ofSize: 14)
        let dateAttributes: [NSAttributedString.Key: Any] = [
            .font: dateFont,
            .foregroundColor: UIColor.gray
        ]

        let dateRect = CGRect(
            x: margin,
            y: pageRect.height - margin - 30,
            width: pageRect.width - (margin * 2),
            height: 20
        )

        dateText.draw(in: dateRect, withAttributes: dateAttributes)

        // Decorative element
        let decorativeText = "✨ 📖 ✨"
        let decorativeFont = UIFont.systemFont(ofSize: 32)
        let decorativeAttributes: [NSAttributedString.Key: Any] = [
            .font: decorativeFont
        ]

        let decorativeSize = decorativeText.size(withAttributes: decorativeAttributes)
        let decorativeRect = CGRect(
            x: (pageRect.width - decorativeSize.width) / 2,
            y: pageRect.height / 2,
            width: decorativeSize.width,
            height: decorativeSize.height
        )

        decorativeText.draw(in: decorativeRect, withAttributes: decorativeAttributes)
    }

    private func createContentPages(
        story: Story,
        images: [UUID: UIImage],
        pageRect: CGRect,
        margin: CGFloat
    ) {
        var currentY: CGFloat = margin
        let contentWidth = pageRect.width - (margin * 2)

        for section in story.sections.sorted(by: { $0.order < $1.order }) {
            guard section.isComplete else { continue }

            // Check if we need a new page
            if currentY > pageRect.height - margin - 100 {
                UIGraphicsBeginPDFPage()
                currentY = margin
            }

            // Section header
            let sectionTitle = "\(section.type.emoji) \(section.type.rawValue)"
            let headerFont = UIFont.boldSystemFont(ofSize: 20)
            let headerAttributes: [NSAttributedString.Key: Any] = [
                .font: headerFont,
                .foregroundColor: UIColor(red: 0.3, green: 0.4, blue: 0.6, alpha: 1.0)
            ]

            let headerRect = CGRect(x: margin, y: currentY, width: contentWidth, height: 30)
            sectionTitle.draw(in: headerRect, withAttributes: headerAttributes)
            currentY += 40

            // Section content
            for card in section.cards.sorted(by: { $0.order < $1.order }) {
                guard let response = section.responses[card.id],
                      response.isComplete else { continue }

                // Text content
                if let text = response.textContent, !text.isEmpty {
                    let textFont = UIFont.systemFont(ofSize: 14)
                    let paragraphStyle = NSMutableParagraphStyle()
                    paragraphStyle.lineSpacing = 4

                    let textAttributes: [NSAttributedString.Key: Any] = [
                        .font: textFont,
                        .foregroundColor: UIColor.black,
                        .paragraphStyle: paragraphStyle
                    ]

                    let textSize = text.boundingRect(
                        with: CGSize(width: contentWidth, height: .greatestFiniteMagnitude),
                        options: [.usesLineFragmentOrigin],
                        attributes: textAttributes,
                        context: nil
                    ).size

                    // Check if we need a new page
                    if currentY + textSize.height > pageRect.height - margin {
                        UIGraphicsBeginPDFPage()
                        currentY = margin
                    }

                    let textRect = CGRect(x: margin, y: currentY, width: contentWidth, height: textSize.height)
                    text.draw(in: textRect, withAttributes: textAttributes)
                    currentY += textSize.height + 15
                }

                // Image content
                if let imagePath = response.finalImagePath,
                   let image = images[response.cardId] {

                    let imageHeight: CGFloat = 300
                    let imageWidth = contentWidth

                    // Check if we need a new page
                    if currentY + imageHeight > pageRect.height - margin {
                        UIGraphicsBeginPDFPage()
                        currentY = margin
                    }

                    let imageRect = CGRect(x: margin, y: currentY, width: imageWidth, height: imageHeight)

                    // Draw image with border
                    let context = UIGraphicsGetCurrentContext()!
                    context.saveGState()
                    context.setStrokeColor(UIColor.lightGray.cgColor)
                    context.setLineWidth(1)
                    context.stroke(imageRect)

                    image.draw(in: imageRect)
                    context.restoreGState()

                    currentY += imageHeight + 20
                }
            }

            currentY += 20 // Space between sections
        }
    }

    // MARK: - Export Helpers
    func exportPDF(_ pdfDocument: PDFDocument) -> URL? {
        let filename = "Story_\(Date().timeIntervalSince1970).pdf"
        return savePDF(pdfDocument, filename: filename)
    }

    func sharePDF(_ pdfDocument: PDFDocument) -> URL? {
        // Save to temporary directory for sharing
        let tempPath = FileManager.default.temporaryDirectory
        let filename = "MyStory.pdf"
        let pdfPath = tempPath.appendingPathComponent(filename)

        if pdfDocument.write(to: pdfPath) {
            return pdfPath
        }

        return nil
    }
}
