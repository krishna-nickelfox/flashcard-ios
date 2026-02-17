//
//  DummyData.swift
//  flashcard
//
//  Sample data for testing FlashCardView
//

import Foundation

struct DummyData {
    static let flashcards: [WordMeaning] = [
        WordMeaning(
            id: "1",
            chapterId: 1,
            levelId: 1,
            chapterUuid: "uuid-chapter-1",
            chapterName: "Programming Languages",
            keyTerm: "Swift",
            definition: "A powerful and intuitive programming language for iOS, macOS, watchOS, and tvOS. Swift is designed to work with Apple's Cocoa and Cocoa Touch frameworks.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "2",
            chapterId: 2,
            levelId: 1,
            chapterUuid: "uuid-chapter-2",
            chapterName: "UI Frameworks",
            keyTerm: "SwiftUI",
            definition: "A modern way to declare user interfaces for any Apple platform. SwiftUI uses a declarative syntax to build beautiful, dynamic apps.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "3",
            chapterId: 2,
            levelId: 1,
            chapterUuid: "uuid-chapter-2",
            chapterName: "UI Frameworks",
            keyTerm: "UIKit",
            definition: "The framework that provides the required infrastructure for iOS and tvOS apps. It provides the window and view architecture for implementing your interface.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "4",
            chapterId: 3,
            levelId: 2,
            chapterUuid: "uuid-chapter-3",
            chapterName: "Swift Basics",
            keyTerm: "Closure",
            definition: "Self-contained blocks of functionality that can be passed around and used in your code. Closures can capture and store references to variables and constants.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "5",
            chapterId: 3,
            levelId: 2,
            chapterUuid: "uuid-chapter-3",
            chapterName: "Swift Basics",
            keyTerm: "Protocol",
            definition: "A blueprint of methods, properties, and other requirements that suit a particular task or piece of functionality. Protocols can be adopted by classes, structures, and enumerations.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "6",
            chapterId: 3,
            levelId: 2,
            chapterUuid: "uuid-chapter-3",
            chapterName: "Swift Basics",
            keyTerm: "Optional",
            definition: "A type that represents either a wrapped value or nil, the absence of a value. Optionals are used when a value may be absent.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "7",
            chapterId: 4,
            levelId: 3,
            chapterUuid: "uuid-chapter-4",
            chapterName: "Concurrency",
            keyTerm: "Async/Await",
            definition: "Modern concurrency features in Swift that make asynchronous code easier to write and read. They provide a structured way to write concurrent code.",
            addToStudyDeck: false
        ),
        WordMeaning(
            id: "8",
            chapterId: 5,
            levelId: 3,
            chapterUuid: "uuid-chapter-5",
            chapterName: "Reactive Programming",
            keyTerm: "Combine",
            definition: "A framework that provides a declarative Swift API for processing values over time. It allows you to write functional reactive code.",
            addToStudyDeck: false
        )
    ]
}
