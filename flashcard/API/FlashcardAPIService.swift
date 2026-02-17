//
//  FlashcardAPIService.swift
//  flashcard
//
//  API Service for Flashcard operations
//

import Foundation

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case serverError(String)
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .serverError(let message):
            return "Server error: \(message)"
        }
    }
}

class FlashcardAPIService {
    private let baseURL: String
    private let authToken: String
    
    init(baseURL: String, authToken: String) {
        self.baseURL = baseURL
        self.authToken = authToken
    }
    
    // MARK: - Get Flashcards Content
    func getFlashcardsContent(
        endpoint: String,
        legacyAppId: String,
        chapterIds: [String]
    ) async throws -> [WordMeaning] {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        print("=== Get Flashcards Request ===")
        print("URL: \(url.absoluteString)")
        print("Legacy App ID: \(legacyAppId)")
        print("Chapter IDs: \(chapterIds)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        
        let requestBody = FlashcardsContentRequest(
            legacyAppId: legacyAppId,
            chapterIds: chapterIds
        )
        
        do {
            let encoder = JSONEncoder()
            request.httpBody = try encoder.encode(requestBody)
            
            if let jsonString = String(data: request.httpBody!, encoding: .utf8) {
                print("Request Body: \(jsonString)")
            }
        } catch {
            throw APIError.decodingError(error)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            print("Response Status Code: \(httpResponse.statusCode)")
            
            // Log response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("API Response: \(jsonString)")
            }
            
            guard httpResponse.statusCode == 200 else {
                throw APIError.serverError("Status code: \(httpResponse.statusCode)")
            }
            
            let decoder = JSONDecoder()
            let apiResponse = try decoder.decode(FlashcardsContentResponse.self, from: data)
            
            if apiResponse.error {
                throw APIError.serverError(apiResponse.message)
            }
            
            guard let flashcards = apiResponse.data?.moduleContent else {
                return []
            }
            
            return flashcards.map { $0.toWordMeaning() }
            
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
    
    // MARK: - Update Study Deck
    func updateStudyDeck(
        endpoint: String,
        flashcardId: String,
        legacyAppId: String,
        isAdded: Bool
    ) async throws -> StudyDeckUpdateResponse {
        // Construct URL with query parameter
        let fullEndpoint = "\(endpoint)/\(flashcardId)?legacy_app_id=\(legacyAppId)"
        guard let url = URL(string: baseURL + fullEndpoint) else {
            throw APIError.invalidURL
        }
        
        print("=== Update Study Deck Request ===")
        print("URL: \(url.absoluteString)")
        print("Method: PATCH")
        print("Flashcard ID: \(flashcardId)")
        print("Legacy App ID: \(legacyAppId)")
        print("Is Added: \(isAdded)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("Bearer \(authToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        
        let requestBody = StudyDeckUpdateRequest(isAdded: isAdded)
        
        do {
            let encoder = JSONEncoder()
            request.httpBody = try encoder.encode(requestBody)
            
            if let jsonString = String(data: request.httpBody!, encoding: .utf8) {
                print("Request Body: \(jsonString)")
            }
        } catch {
            throw APIError.decodingError(error)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            print("Response Status Code: \(httpResponse.statusCode)")
            
            // Log response for debugging
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Update Study Deck Response: \(jsonString)")
            }
            
            guard httpResponse.statusCode == 200 else {
                throw APIError.serverError("Status code: \(httpResponse.statusCode)")
            }
            
            let decoder = JSONDecoder()
            let apiResponse = try decoder.decode(StudyDeckUpdateResponse.self, from: data)
            
            if apiResponse.error {
                throw APIError.serverError(apiResponse.message)
            }
            
            return apiResponse
            
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.networkError(error)
        }
    }
}
