//
//  PDFService.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/21/26.
//

import PDFKit
import Foundation

class PDFService {
    static let shared = PDFService()
    private init() {}
    
    private let maxCharacters = 20000
    
    struct PDFResult {
        let text: String
        let totalPages: Int
        let processedPages: Int
        let wasTruncated: Bool
        let fileName: String
    }
    
    func extractText(from url: URL,
                     completion: @escaping (Result<PDFResult, Error>) -> Void) {
        
        DispatchQueue.global(qos: .userInitiated).async {
            guard url.startAccessingSecurityScopedResource() else {
                let error = NSError(domain: "PDFService", code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "Could not access the PDF file."])
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }
            
            guard let pdf = PDFDocument(url: url) else {
                let error = NSError(domain: "PDFService", code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "Could not open PDF."])
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            let totalPages = pdf.pageCount
            var extractedText = ""
            var processedPages = 0
            
            for i in 0..<totalPages {
                guard let page = pdf.page(at: i) else { continue }
                
                if let pageText = page.string, !pageText.isEmpty {
                    extractedText += pageText + "\n\n"
                    processedPages += 1
                }
                
                if extractedText.count >= self.maxCharacters {
                    extractedText = String(
                        extractedText.prefix(self.maxCharacters))
                    break
                }
            }
            
            guard !extractedText.isEmpty else {
                let error = NSError(domain: "PDFService", code: -3,
                    userInfo: [NSLocalizedDescriptionKey:
                        "No text found. This PDF may be image-based. Try taking a photo instead."])
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            let wasTruncated = processedPages < totalPages
            
            print("PDF: \(totalPages) total pages")
            print("PDF: Processed \(processedPages) pages")
            print("PDF: \(extractedText.count) characters")
            
            let result = PDFResult(
                text: extractedText,
                totalPages: totalPages,
                processedPages: processedPages,
                wasTruncated: wasTruncated,
                fileName: url.lastPathComponent
            )
            
            DispatchQueue.main.async { completion(.success(result)) }
        }
    }
}
