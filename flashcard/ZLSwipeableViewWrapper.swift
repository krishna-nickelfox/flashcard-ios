//
//  ZLSwipeableViewWrapper.swift
//  flashcard
//
//  SwiftUI wrapper for ZLSwipeableView with card stack
//

import SwiftUI
import UIKit

struct ZLSwipeableViewWrapper: UIViewRepresentable {
    let flashcards: [WordMeaning]
    let cardType: FlashCardType
    let isDarkMode: Bool
    @Binding var currentIndex: Int
    @Binding var coordinatorRef: Coordinator?
    
    func makeUIView(context: Context) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .clear
        
        let swipeableView = ZLSwipeableView(frame: .zero)
        swipeableView.backgroundColor = .clear
        swipeableView.numberOfActiveView = 3 // Show 3 cards stacked
        swipeableView.translatesAutoresizingMaskIntoConstraints = false
        swipeableView.delegate = context.coordinator // Set delegate for rewind
        
        // Configure swipe behavior
        swipeableView.minTranslationInPercent = 0.15 // Reduced from 0.25 - easier to swipe
        swipeableView.minVelocityInPointPerSecond = 500 // Reduced from 750 - easier to swipe
        swipeableView.allowedDirection = .All // Allow all directions
        swipeableView.onlySwipeTopCard = true // Only top card is swipeable
        
        containerView.addSubview(swipeableView)
        
        // Center the swipeable view
        NSLayoutConstraint.activate([
            swipeableView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            swipeableView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            swipeableView.widthAnchor.constraint(equalTo: containerView.widthAnchor),
            swipeableView.heightAnchor.constraint(equalTo: containerView.heightAnchor)
        ])
        
        context.coordinator.swipeableView = swipeableView
        context.coordinator.flashcards = flashcards
        context.coordinator.cardType = cardType
        context.coordinator.isDarkMode = isDarkMode
        context.coordinator.currentIndex = currentIndex
        
        // Expose coordinator to ContentView
        DispatchQueue.main.async {
            coordinatorRef = context.coordinator
        }
        
        swipeableView.nextView = {
            return context.coordinator.nextCardView()
        }
        
        swipeableView.didStart = { view, location in
            print("Started swiping at: \(location)")
        }
        
        swipeableView.swiping = { view, location, translation in
            print("Swiping - translation: \(translation)")
        }
        
        swipeableView.didSwipe = { view, direction, vector in
            print("Did swipe in direction: \(direction)")
            context.coordinator.handleSwipe(direction: direction)
        }
        
        swipeableView.didCancel = { view in
            print("Card swipe cancelled")
        }
        
        swipeableView.didEnd = { view, location in
            print("Swipe ended at: \(location)")
        }
        
        return containerView
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        guard let swipeableView = uiView.subviews.first as? ZLSwipeableView else { return }
        
        let previousCardType = context.coordinator.cardType
        let previousDarkMode = context.coordinator.isDarkMode
        context.coordinator.cardType = cardType
        context.coordinator.isDarkMode = isDarkMode
        context.coordinator.flashcards = flashcards
        
        // Reload all views immediately if card type or dark mode changed
        if previousCardType != cardType || previousDarkMode != isDarkMode {
            print("Card type or dark mode changed - reloading all cards")
            
            // Reset the loaded card index to current position
            context.coordinator.loadedCardIndex = currentIndex
            
            // Remove all active views
            let activeViews = swipeableView.activeViews()
            for view in activeViews {
                swipeableView.discardTopCard()
            }
            
            // Reload with new card type/dark mode
            swipeableView.loadViews()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(currentIndex: $currentIndex)
    }
    
    class Coordinator: NSObject, FlashCardViewProtocol, ZLSwipeableViewDelegate {
        @Binding var currentIndex: Int
        var flashcards: [WordMeaning] = []
        var cardType: FlashCardType = .keyTerm
        var isDarkMode: Bool = false
        var loadedCardIndex = 0
        weak var swipeableView: ZLSwipeableView?
        
        init(currentIndex: Binding<Int>) {
            self._currentIndex = currentIndex
        }
        
        func nextCardView() -> UIView? {
            guard !flashcards.isEmpty else { return nil }
            
            // Loop infinitely by using modulo
            let actualIndex = loadedCardIndex % flashcards.count
            let wordMeaning = flashcards[actualIndex]
            let frame = CGRect(x: 0, y: 0, width: 350, height: 500)
            
            let cardView = FlashCardView(
                frame: frame,
                wordMeaning: wordMeaning,
                cardType: cardType,
                hidePreviousButton: false,
                isDarkMode: isDarkMode
            )
            cardView.delegate = self
            cardView.isUserInteractionEnabled = true
            cardView.backgroundColor = .clear
            
            print("Created card \(loadedCardIndex) (actual: \(actualIndex)): \(wordMeaning.word)")
            
            loadedCardIndex += 1
            return cardView
        }
        
        func handleSwipe(direction: Direction) {
            print("Handling swipe - current index: \(currentIndex), direction: \(direction)")
            
            // Loop infinitely using modulo
            DispatchQueue.main.async {
                self.currentIndex = (self.currentIndex + 1) % self.flashcards.count
                print("Updated index to: \(self.currentIndex)")
            }
        }
        
        func didTapNextButton() {
            swipeableView?.swipeTopView(inDirection: .Right)
        }
        
        func didTapPreviousButton() {
            guard !flashcards.isEmpty else { return }
            
            // Loop backwards infinitely using modulo
            DispatchQueue.main.async {
                self.currentIndex = (self.currentIndex - 1 + self.flashcards.count) % self.flashcards.count
            }
            
            // Trigger rewind
            let previousIndex = (currentIndex - 1 + flashcards.count) % flashcards.count
            swipeableView?.rewind(viewIndex: previousIndex)
        }
        
        // MARK: - ZLSwipeableViewDelegate
        func getPreviousCard() -> UIView? {
            guard !flashcards.isEmpty else { return nil }
            
            // Loop backwards infinitely using modulo
            let previousIndex = (currentIndex - 1 + flashcards.count) % flashcards.count
            let wordMeaning = flashcards[previousIndex]
            let frame = CGRect(x: 0, y: 0, width: 350, height: 500)
            
            let cardView = FlashCardView(
                frame: frame,
                wordMeaning: wordMeaning,
                cardType: cardType,
                hidePreviousButton: false,
                isDarkMode: isDarkMode
            )
            cardView.delegate = self
            
            // Adjust loaded index to maintain proper card loading
            loadedCardIndex = currentIndex
            
            return cardView
        }
        
        func passViewIndexValue(viewIndexValue: Int) {
            // Optional: handle view index updates
        }
    }
}
