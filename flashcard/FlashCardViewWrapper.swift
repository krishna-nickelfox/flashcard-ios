//
//  FlashCardViewWrapper.swift
//  flashcard
//
//  SwiftUI wrapper for UIKit FlashCardView
//

import SwiftUI
import UIKit

struct FlashCardViewWrapper: UIViewRepresentable {
    let wordMeaning: WordMeaning
    let cardType: FlashCardType
    let isDarkMode: Bool
    let onNext: () -> Void
    let onPrevious: () -> Void
    
    func makeUIView(context: Context) -> FlashCardView {
        let frame = CGRect(x: 0, y: 0, width: 350, height: 500)
        let cardView = FlashCardView(
            frame: frame,
            wordMeaning: wordMeaning,
            cardType: cardType,
            hidePreviousButton: false,
            isDarkMode: isDarkMode
        )
        cardView.delegate = context.coordinator
        return cardView
    }
    
    func updateUIView(_ uiView: FlashCardView, context: Context) {
        // Update the view if needed
        uiView.wordMeaning = wordMeaning
        uiView.isDarkMode = isDarkMode
        uiView.setup()
        uiView.initialSetup()
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onNext: onNext, onPrevious: onPrevious)
    }
    
    class Coordinator: NSObject, FlashCardViewProtocol {
        let onNext: () -> Void
        let onPrevious: () -> Void
        
        init(onNext: @escaping () -> Void, onPrevious: @escaping () -> Void) {
            self.onNext = onNext
            self.onPrevious = onPrevious
        }
        
        func didTapNextButton() {
            onNext()
        }
        
        func didTapPreviousButton() {
            onPrevious()
        }
    }
}
