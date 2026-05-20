//
//  OpenAIService.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/8/26.
//

import Foundation

struct FlashcardPair {
    let question: String
    let answer: String
}

class OpenAIService {
    static let shared = OpenAIService()
    private init() {}
    
    private let apiURL = URL(string: "https://api.openai.com/v1/chat/completions")!
    
    private var apiKey: String {
        guard let key = Bundle.main.infoDictionary?["OPENAI_API_KEY"] as? String else {
            fatalError("OPENAI_API_KEY not found in Info.plist")
        }
        return key
    }
    
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30  // 30 second timeout
        config.timeoutIntervalForResource = 60
        return URLSession(configuration: config)
    }()
    
    func generateFlashcards(from text: String,
                            count: Int = 8,
                            completion: @escaping (Result<[FlashcardPair], Error>) -> Void) {
        
        let maxInputChars = 4000
        let trimmedText = text.count > maxInputChars
            ? String(text.prefix(maxInputChars))
            : text
        
        print("Input text: \(text.count) chars → trimmed to \(trimmedText.count) chars")
        
        let systemPrompt = """
            You are a study assistant. Generate exactly \(count) flashcard Q&A pairs \
            STRICTLY from the provided text only.
            
            Rules:
            - ONLY use information explicitly present in the text below
            - Do NOT add outside knowledge or general facts not in the text
            - Questions should test understanding of the provided content
            - Answers must be directly supported by the text
            - Cover the most important concepts in the text
            - Vary question types: definitions, explanations, comparisons
            - If the text has insufficient content for \(count) cards, \
              generate as many as the content supports
            
            Return ONLY valid JSON, no markdown, no extra text:
            [{"question":"...","answer":"..."}]
            """
        
        let userMessage = "Generate flashcards from this text:\n\n\(trimmedText)"
        let maxTokens = min(count * 80, 2000)
        let requestBody: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": userMessage]
            ],
            "max_tokens": maxTokens,
            "temperature": 0.3
        ]
        
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        guard let httpBody = try? JSONSerialization.data(withJSONObject: requestBody) else {
            completion(.failure(NSError(domain: "OpenAIService", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to encode request"])))
            return
        }
        request.httpBody = httpBody
        
        session.dataTask(with: request) { data, response, error in
            
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse,
               httpResponse.statusCode != 200 {
                let error = NSError(domain: "OpenAIService",
                    code: httpResponse.statusCode,
                    userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode)"])
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let data = data else {
                let error = NSError(domain: "OpenAIService", code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "No data received"])
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            do {
                guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let choices = json["choices"] as? [[String: Any]],
                      let firstChoice = choices.first,
                      let message = firstChoice["message"] as? [String: Any],
                      let content = message["content"] as? String else {
                    throw NSError(domain: "OpenAIService", code: -3,
                        userInfo: [NSLocalizedDescriptionKey: "Unexpected response format"])
                }
                
                guard let contentData = content.data(using: .utf8),
                      let pairs = try JSONSerialization.jsonObject(with: contentData) as? [[String: Any]] else {
                    throw NSError(domain: "OpenAIService", code: -4,
                        userInfo: [NSLocalizedDescriptionKey: "Could not parse flashcard JSON"])
                }
                
                let flashcards = pairs.compactMap { dict -> FlashcardPair? in
                    guard let question = dict["question"] as? String,
                          let answer = dict["answer"] as? String else { return nil }
                    return FlashcardPair(question: question, answer: answer)
                }
                
                guard !flashcards.isEmpty else {
                    throw NSError(domain: "OpenAIService", code: -5,
                        userInfo: [NSLocalizedDescriptionKey: "AI returned no flashcards"])
                }
                
                DispatchQueue.main.async { completion(.success(flashcards)) }
                
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
            
        }.resume()
    }
}
