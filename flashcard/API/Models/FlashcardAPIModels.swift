//
//  FlashcardAPIModels.swift
//  flashcard
//
//  API Models for Flashcard Content
//

import Foundation

// MARK: - Request Models
struct FlashcardsContentRequest: Codable {
    let legacyAppId: String
    let chapterIds: [String]
    
    enum CodingKeys: String, CodingKey {
        case legacyAppId = "legacy_app_id"
        case chapterIds = "chapter_ids"
    }
}

struct StudyDeckUpdateRequest: Codable {
    let isAdded: Bool
    
    enum CodingKeys: String, CodingKey {
        case isAdded = "is_added"
    }
}

// MARK: - Response Models
struct FlashcardsContentResponse: Codable {
    let code: Int
    let status: Int
    let message: String
    let error: Bool
    let data: FlashcardsContentData?
}

struct FlashcardsContentData: Codable {
    let moduleContent: [FlashcardAPIItem]
    
    enum CodingKeys: String, CodingKey {
        case moduleContent = "moduleContent"
    }
}

struct FlashcardAPIItem: Codable {
    let flashcardId: String
    let chapterId: String
    let chapterNumber: Int
    let chapterTitle: String
    let levelId: Int?
    let keyterm: String
    let definition: String
    let isDecked: Bool
    
    enum CodingKeys: String, CodingKey {
        case flashcardId = "flashcard_id"
        case chapterId = "chapter_id"
        case chapterNumber = "chapter_number"
        case chapterTitle = "chapter_title"
        case levelId = "level_id"
        case keyterm
        case definition
        case isDecked = "is_decked"
    }
    
    // Convert API model to WordMeaning
    func toWordMeaning() -> WordMeaning {
        return WordMeaning(
            id: flashcardId,
            chapterId: chapterNumber,
            levelId: levelId,
            chapterUuid: chapterId,
            chapterName: chapterTitle,
            keyTerm: keyterm,
            definition: definition,
            addToStudyDeck: isDecked
        )
    }
}

struct StudyDeckUpdateResponse: Codable {
    let code: Int
    let status: Int
    let message: String
    let error: Bool
    let data: String
}
