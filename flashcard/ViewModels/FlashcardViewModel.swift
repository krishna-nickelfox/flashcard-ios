//
//  FlashcardViewModel.swift
//  flashcard
//
//  ViewModel for managing flashcard data and API interactions
//

import Foundation
import SwiftUI

@MainActor
class FlashcardViewModel: ObservableObject {
    @Published var flashcards: [WordMeaning] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let apiService: FlashcardAPIService
    private let config: FlashcardAPIConfig
    
    init(config: FlashcardAPIConfig) {
        self.config = config
        self.apiService = FlashcardAPIService(
            baseURL: config.apiBaseURL,
            authToken: config.authToken
        )
    }
    
    // MARK: - Fetch Flashcards
    func fetchFlashcards() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedFlashcards = try await apiService.getFlashcardsContent(
                endpoint: config.flashcardsContentEndpoint,
                legacyAppId: config.legacyAppId,
                chapterIds: config.chapterIds
            )
            
            flashcards = fetchedFlashcards
            print("Successfully fetched \(flashcards.count) flashcards")
            
        } catch {
            errorMessage = error.localizedDescription
            print("Error fetching flashcards: \(error.localizedDescription)")
            
            // Fallback to dummy data on error
            flashcards = DummyData.flashcards
        }
        
        isLoading = false
    }
    
    // MARK: - Update Study Deck
    func updateStudyDeck(flashcardId: String, isAdded: Bool) async {
        do {
            let response = try await apiService.updateStudyDeck(
                endpoint: config.updateStudyDeckEndpoint,
                flashcardId: flashcardId,
                legacyAppId: config.legacyAppId,
                isAdded: isAdded
            )
            
            print("Study deck updated: \(response.message)")
            
            // Update local state
            if let index = flashcards.firstIndex(where: { $0.id == flashcardId }) {
                flashcards[index].addToStudyDeck = isAdded
            }
            
        } catch {
            errorMessage = error.localizedDescription
            print("Error updating study deck: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Toggle Study Deck
    func toggleStudyDeck(at index: Int) async {
        guard index < flashcards.count else { return }
        
        let flashcard = flashcards[index]
        let newStatus = !flashcard.addToStudyDeck
        
        // Optimistically update UI
        flashcards[index].addToStudyDeck = newStatus
        
        // Make API call
        await updateStudyDeck(flashcardId: flashcard.id, isAdded: newStatus)
    }
}
