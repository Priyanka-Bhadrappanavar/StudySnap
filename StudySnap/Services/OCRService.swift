//
//  OCRService.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/8/26.
//
import Vision
import UIKit

class OCRService {
    static let shared = OCRService()
    private init() {}
    
    func extractText(from image: UIImage, completion: @escaping (String?) -> Void) {
        
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }
        
        let request = VNRecognizeTextRequest { request, error in
            
            guard error == nil else {
                print("OCR error: \(error!.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(nil)
                return
            }
            
            let text = observations
                .compactMap { $0.topCandidates(1).first?.string }
                .joined(separator: "\n")
            
            completion(text.isEmpty ? nil : text)
        }
        
        request.recognitionLevel = .accurate
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                print("Failed to perform OCR: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
}
