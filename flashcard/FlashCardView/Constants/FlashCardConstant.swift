//
//  FlashCardConstant.swift
//  FlashCard
//
//  Created by Nickelfox on 21/07/23.
//  Copyright © 2023 Nickelfox. All rights reserved.
//

import Foundation


struct FlashCardConstant {
    
    // Default language code - can be changed to "es" for Spanish
    private static let languageCode = "en"
    
    static var keyTerms: String {
        switch languageCode {
        case "es":
            return "Términos clave"
        default:
            return "Key Terms"
        }
    }

    
    static var definitions: String {
        switch languageCode {
        case "es":
            return "Definiciones"
        default:
            return "Definitions"
        }
    }
    
    static var searchForaChapter: String {
        switch languageCode {
        case "es":
            return "Buscar un capítulo"
        default:
            return "Search for a chapter"
        }
    }
    
    static var chapters: String {
        switch languageCode {
        case "es":
            return "Capítulos"
        default:
            return "Chapters"
        }
    }
    
    static var chapter: String {
        switch languageCode {
        case "es":
            return "Capítulo"
        default:
            return "Chapter"
        }
    }

    static var selectChapters: String {
        switch languageCode {
        case "es":
            return "Seleccionar capítulos"
        default:
            return "Select Chapters"
        }
    }
    
    static var selectAll: String {
        switch languageCode {
        case "es":
            return "Seleccionar todo"
        default:
            return "Select All"
        }
    }
    
    static var unSelectAll: String {
        switch languageCode {
        case "es":
            return "Deselecciona todo"
        default:
            return "Unselect All"
        }
    }
    
    static var selected: String {
        switch languageCode {
        case "es":
            return "Seleccionado"
        default:
            return "Selected"
        }
    }

    static var flashcards: String {
        switch languageCode {
        case "es":
            return "Tarjetas"
        default:
            return "Flashcards"
        }
    }

    static var revealWord: String {
        switch languageCode {
        case "es":
            return "Revelar la palabra"
        default:
            return "Reveal Word"
        }
    }

    static var hideWord: String {
        switch languageCode {
        case "es":
            return "Esconderse"
        default:
            return "Hide Word"
        }
    }
    
    static var revealMeaning: String {
        switch languageCode {
        case "es":
            return "Revelar significado"
        default:
            return "Reveal Meaning"
        }
    }

    static var hideMeaning: String {
        switch languageCode {
        case "es":
            return "Esconderse"
        default:
            return "Hide Meaning"
        }
    }

    static var previous: String {
        switch languageCode {
        case "es":
            return "Anterior"
        default:
            return "Previous"
        }
    }

    static var next: String {
        switch languageCode {
        case "es":
            return "Próximo"
        default:
            return "Next"
        }
    }

    static var noInternetMessage: String {
        switch languageCode {
        case "es":
            return "Sin conexión a Internet"
        default:
            return "No Internet Connection"
        }
    }
    
    static var ok: String {
        switch languageCode {
        case "es":
            return "De acuerdo"
        default:
            return "Ok"
        }
    }
    
    static var error: String {
        switch languageCode {
        case "es":
            return "Error"
        default:
            return "Error"
        }
    }
    
    static var unknownError: String {
        switch languageCode {
        case "es":
            return "Ocurrió un error desconocido"
        default:
            return "Unknown error occurred"
        }
    }
    
    static var unableToParse: String {
        switch languageCode {
        case "es":
            return "incapaz de leer flashcards"
        default:
            return "unable to read flashcards"
        }
    }
    
    static var allSelected: String {
        switch languageCode {
        case "es":
            return "Todo seleccionado"
        default:
            return "All Selected"
        }
    }
    
    static var noResultsFound: String {
        switch languageCode {
        case "es":
            return "No se han encontrado resultados"
        default:
            return "No results found"
        }
    }
    
    static var noKeyTermsFound: String {
        switch languageCode {
        case "es":
            return "No hay términos clave enumerados en este capítulo"
        default:
            return "No key terms listed in this chapter"
        }
    }
    
    static let flashCardView = "FlashCardView"
    static let searchField = "searchField"
    static let clearButton = "clearButton"
    static let flashCardDataFileName = "FlashCardData.xml"
    static let chaptersWordMeaning = "ChaptersWordMeaning"
    static let json = "json"
    static let jsonKeyPath = "key_terms"
    static let flashcard = "Flashcard"
    static let flashCard = "FlashCard"
    static let offlineFlashcards = "offline_flashcards.json"
    static let flashCardXMLData = "FlashCardXMLData.xml"
}
