//
//  FlashcardEnum.swift
//  FlashCard
//
//  Created by Nickelfox on 21/07/23.
//  Copyright © 2023 Nickelfox. All rights reserved.
//

enum FlashCardType: String {
    case keyTerm = "Key Terms"
    case definition = "Definitions"
    
    var localisedText: String {
        switch self {
        case .keyTerm:
            return FlashCardConstant.keyTerms
        case .definition:
            return FlashCardConstant.definitions
        }
    }
    
}
