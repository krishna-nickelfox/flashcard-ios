//
//  FlashcardAPIConfig.swift
//  flashcard
//
//  Configuration for Flashcard API
//

import Foundation

struct FlashcardAPIConfig {
    let apiBaseURL: String
    let flashcardsContentEndpoint: String
    let updateStudyDeckEndpoint: String
    let authToken: String
    let legacyAppId: String
    let chapterIds: [String]
    
    init(
        apiBaseURL: String,
        flashcardsContentEndpoint: String,
        updateStudyDeckEndpoint: String,
        authToken: String,
        legacyAppId: String,
        chapterIds: [String]
    ) {
        self.apiBaseURL = apiBaseURL
        self.flashcardsContentEndpoint = flashcardsContentEndpoint
        self.updateStudyDeckEndpoint = updateStudyDeckEndpoint
        self.authToken = authToken
        self.legacyAppId = legacyAppId
        self.chapterIds = chapterIds
    }
    
    // Default configuration (can be overridden)
    static var `default`: FlashcardAPIConfig {
        return FlashcardAPIConfig(
            apiBaseURL: "https://api.dev.oklahoma.foxlabs.in/api/v1/",
            flashcardsContentEndpoint: "app-content/flashcards/chapters/content",
            updateStudyDeckEndpoint: "user/flashcards/study-deck",
            authToken: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI4OTE3ZjVkNi04NmUxLTQ1MDktODM0Yy1lZWJkMTc3Mjc5NjUiLCJlbWFpbCI6InNvbmlhLnZlcm1hQG5pY2tlbGZveC5jb20iLCJzZXNzaW9uSWQiOiJhMjcxNGYzMS1mZDBhLTQ0MWUtYTM2Yy05Zjg1ZjU3OGFhZGQiLCJ0eXBlIjoiYWNjZXNzIiwiaWF0IjoxNzcxMzEzNjY2LCJleHAiOjE3NzEzMTQ1NjZ9.jomHQ4hkBjcTJP_8ZE2D72cGU2uuRPxtrtsIC6kLB78",
            legacyAppId: "E8",
            chapterIds: ["7362b383-0c95-4f65-8f52-b17357fdf354"]
        )
    }
}
