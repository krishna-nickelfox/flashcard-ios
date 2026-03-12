//
//  ZLSwipeableViewSwiftUIWrapper.swift
//  flashcard
//
//  SwiftUI wrapper for ZLSwipeableView using SwiftUI cards
//

import SwiftUI
import UIKit

struct ZLSwipeableViewSwiftUIWrapper: UIViewRepresentable {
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
        swipeableView.numberOfActiveView = 3
        swipeableView.translatesAutoresizingMaskIntoConstraints = false
        swipeableView.delegate = context.coordinator
        
        // Configure swipe behavior
        swipeableView.minTranslationInPercent = 0.15
        swipeableView.minVelocityInPointPerSecond = 500
        swipeableView.allowedDirection = .All
        swipeableView.onlySwipeTopCard = true
        
        containerView.addSubview(swipeableView)
        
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
        
        DispatchQueue.main.async {
            coordinatorRef = context.coordinator
        }
        
        swipeableView.nextView = {
            return context.coordinator.nextCardView()
        }
        
        swipeableView.didSwipe = { view, direction, vector in
            context.coordinator.handleSwipe(direction: direction)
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
        
        if previousCardType != cardType || previousDarkMode != isDarkMode {
            context.coordinator.loadedCardIndex = currentIndex
            
            let activeViews = swipeableView.activeViews()
            for _ in activeViews {
                swipeableView.discardTopCard()
            }
            
            swipeableView.loadViews()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(currentIndex: $currentIndex)
    }
    
    class Coordinator: NSObject, ZLSwipeableViewDelegate {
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
            
            let actualIndex = loadedCardIndex % flashcards.count
            let wordMeaning = flashcards[actualIndex]
            
            // First card loaded is the top card
            let isTopCard = (loadedCardIndex == currentIndex)
            
            // Create SwiftUI view
            let swiftUIView = FlashCardSwiftUIView(
                wordMeaning: wordMeaning,
                cardType: cardType,
                isDarkMode: isDarkMode,
                isTopCard: isTopCard
            )
            
            // Wrap in UIHostingController
            let hostingController = UIHostingController(rootView: swiftUIView)
            hostingController.view.backgroundColor = .clear
            hostingController.view.frame = CGRect(x: 0, y: 0, width: 350, height: 500)
            
            // Start with zero opacity to hide the card while it's being added
            hostingController.view.alpha = 0.0
            
            // Fade in after a short delay to allow positioning
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                UIView.animate(withDuration: 0.3) {
                    hostingController.view.alpha = 1.0
                }
            }
            
            loadedCardIndex += 1
            return hostingController.view
        }
        
        func handleSwipe(direction: Direction) {
            DispatchQueue.main.async {
                self.currentIndex = (self.currentIndex + 1) % self.flashcards.count
            }
        }
        
        func didTapNextButton() {
            swipeableView?.swipeTopView(inDirection: .Right)
        }
        
        func didTapPreviousButton() {
            guard !flashcards.isEmpty else { return }
            
            DispatchQueue.main.async {
                self.currentIndex = (self.currentIndex - 1 + self.flashcards.count) % self.flashcards.count
            }
            
            let previousIndex = (currentIndex - 1 + flashcards.count) % flashcards.count
            swipeableView?.rewind(viewIndex: previousIndex)
        }
        
        // MARK: - ZLSwipeableViewDelegate
        func getPreviousCard() -> UIView? {
            guard !flashcards.isEmpty else { return nil }
            
            let previousIndex = (currentIndex - 1 + flashcards.count) % flashcards.count
            let wordMeaning = flashcards[previousIndex]
            
            // Previous card becomes the top card
            let isTopCard = true
            
            let swiftUIView = FlashCardSwiftUIView(
                wordMeaning: wordMeaning,
                cardType: cardType,
                isDarkMode: isDarkMode,
                isTopCard: isTopCard
            )
            
            let hostingController = UIHostingController(rootView: swiftUIView)
            hostingController.view.backgroundColor = .clear
            hostingController.view.frame = CGRect(x: 0, y: 0, width: 350, height: 500)
            
            // Start with zero opacity
            hostingController.view.alpha = 0.0
            
            // Fade in after positioning
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                UIView.animate(withDuration: 0.3) {
                    hostingController.view.alpha = 1.0
                }
            }
            
            loadedCardIndex = currentIndex
            
            return hostingController.view
        }
        
        func passViewIndexValue(viewIndexValue: Int) {
            // Optional
        }
    }
}
