//
//  ContentView.swift
//  flashcard
//
//  Created by Sameer Bhati on 12/02/26.
//

import SwiftUI

struct ContentView: View {
    // API Configuration (passed as props)
    let apiConfig: FlashcardAPIConfig
    
    // ViewModel
    @StateObject private var viewModel: FlashcardViewModel
    
    // UI State
    @State private var currentIndex = 0
    @State private var cardType: FlashCardType = .keyTerm
    @State private var coordinatorRef: ZLSwipeableViewWrapper.Coordinator?
    
    var currentFlashcard: WordMeaning? {
        guard currentIndex < viewModel.flashcards.count else { return nil }
        return viewModel.flashcards[currentIndex]
    }
    
    init(apiConfig: FlashcardAPIConfig = .default) {
        self.apiConfig = apiConfig
        _viewModel = StateObject(wrappedValue: FlashcardViewModel(config: apiConfig))
    }
    
    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                // Loading State
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                    
                    Text("Loading Flashcards...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                }
            } else if let errorMessage = viewModel.errorMessage, viewModel.flashcards.isEmpty {
                // Error State (only if no flashcards available)
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text("Error Loading Flashcards")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Button(action: {
                        Task {
                            await viewModel.fetchFlashcards()
                        }
                    }) {
                        Text("Retry")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(Color(hex: "F7C004"))
                            .cornerRadius(25)
                    }
                }
            } else if viewModel.flashcards.isEmpty {
                // Empty State
                VStack(spacing: 20) {
                    Image(systemName: "tray")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                    
                    Text("No Flashcards Available")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.white)
                }
            } else {
                // Content State
                contentView
            }
        }
        .task {
            // Fetch flashcards when view appears
            await viewModel.fetchFlashcards()
        }
    }
    
    private var contentView: some View {
        VStack(spacing: 20) {
            
            // Card Type Selector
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
                    flashcards: viewModel.flashcards,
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
    
    // MARK: - Navigation Handlers
    private func handlePreviousButton() {
        coordinatorRef?.didTapPreviousButton()
    }
    
    private func handleNextButton() {
        coordinatorRef?.didTapNextButton()
    }
    
    // MARK: - Study Deck Handler
    private func toggleStudyDeck() {
        guard currentIndex < viewModel.flashcards.count else { return }
        
        Task {
            await viewModel.toggleStudyDeck(at: currentIndex)
        }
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
