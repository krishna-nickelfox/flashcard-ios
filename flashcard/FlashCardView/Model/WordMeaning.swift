//
//  WordMeaning.swift
//  Model
//
//  Created by Vaibhav Parmar on 21/07/23.
//  Copyright © 2023 AppCenter. All rights reserved.
//

import Foundation

public struct WordMeaning {
    public var id: String
    public var chapterId: Int
    public var levelId: Int?
    public var chapterUuid: String
    public var chapterName: String
    public var keyTerm: String
    public var definition: String
    public var addToStudyDeck: Bool
    
    // Computed properties for backward compatibility
    public var word: String {
        return keyTerm
    }
    
    public var meaning: String {
        return definition
    }
    
    public var chapterNumber: String {
        return String(chapterId)
    }
    
    public init(id: String,
                chapterId: Int,
                levelId: Int? = nil,
                chapterUuid: String = "",
                chapterName: String,
                keyTerm: String,
                definition: String,
                addToStudyDeck: Bool = false) {
        self.id = id
        self.chapterId = chapterId
        self.levelId = levelId
        self.chapterUuid = chapterUuid
        self.chapterName = chapterName
        self.keyTerm = keyTerm
        self.definition = definition
        self.addToStudyDeck = addToStudyDeck
    }
}
