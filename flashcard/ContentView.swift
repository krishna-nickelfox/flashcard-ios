//
//  ContentView.swift
//  flashcard
//
//  Created by Sameer Bhati on 12/02/26.
//

import SwiftUI

struct ContentView: View {
    @State private var currentIndex = 0
    @State private var cardType: FlashCardType = .keyTerm
    @State private var coordinatorRef: ZLSwipeableViewWrapper.Coordinator?
    @State private var flashcardsData = DummyData.flashcards
    
    var currentFlashcard: WordMeaning? {
        guard currentIndex < flashcardsData.count else { return nil }
        return flashcardsData[currentIndex]
    }
    
    let flashcards = DummyData.flashcards
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                HStack(spacing: 20) {
                    Button(action: {
                        cardType = .keyTerm
                    }) {
                        Text("Key Terms")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(cardType == .keyTerm ? .black : .white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(cardType == .keyTerm ? Color(hex: "F7C004") : Color.gray.opacity(0.3))
                            .cornerRadius(20)
                    }
                    
                    Button(action: {
                        cardType = .definition
                    }) {
                        Text("Definitions")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(cardType == .definition ? .black : .white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(cardType == .definition ? Color(hex: "F7C004") : Color.gray.opacity(0.3))
                            .cornerRadius(20)
                    }
                }
                .padding(.top, 10)
                
                Spacer()
                
                // Swipeable Card Stack
                GeometryReader { geometry in
                    ZLSwipeableViewWrapper(
                        flashcards: flashcards,
                        cardType: cardType,
                        currentIndex: $currentIndex,
                        coordinatorRef: $coordinatorRef
                    )
                    .frame(width: min(geometry.size.width - 40, 350), height: 500)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(height: 500)
                
                // Add to Study Deck Checkbox
                Button(action: {
                    toggleStudyDeck()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: currentFlashcard?.addToStudyDeck == true ? "checkmark.square.fill" : "square")
                            .font(.system(size: 24))
                            .foregroundColor(currentFlashcard?.addToStudyDeck == true ? Color(hex: "F7C004") : .white)
                        
                        Text("Add to Study Deck")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.white)
                    }
                    .padding(.vertical, 12)
                }
                .padding(.top, 20)
                
                // Navigation Buttons
                HStack(spacing: 0) {
                    // Previous Button
                    Button(action: {
                        handlePreviousButton()
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                            Text("Previous")
                                .font(.system(size: 18, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                    }
                    
                    Spacer()
                    
                    // Next Button
                    Button(action: {
                        handleNextButton()
                    }) {
                        HStack(spacing: 8) {
                            Text("Next")
                                .font(.system(size: 18, weight: .bold))
                            Image(systemName: "chevron.right")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.top, 20)
            }
        }
    }
    
    // MARK: - Navigation Handlers
    private func handlePreviousButton() {
        coordinatorRef?.didTapPreviousButton()
    }
    
    private func handleNextButton() {
        coordinatorRef?.didTapNextButton()
    }
    
    // MARK: - Study Deck Handler
    private func toggleStudyDeck() {
        guard currentIndex < flashcardsData.count else { return }
        flashcardsData[currentIndex].addToStudyDeck.toggle()
        print("Card '\(flashcardsData[currentIndex].keyTerm)' study deck status: \(flashcardsData[currentIndex].addToStudyDeck)")
    }
}

// Helper extension for hex colors in SwiftUI
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    ContentView()
}
