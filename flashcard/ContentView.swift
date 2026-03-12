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
    @State private var cardType: FlashCardType = .definition
    @State private var coordinatorRef: ZLSwipeableViewSwiftUIWrapper.Coordinator?
    @State private var isDarkMode = false
    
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
            (isDarkMode ? Color.flashcardDarkBackground : Color.flashcardLightBackground)
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                // Loading State
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color.flashcardPrimary))
                        .scaleEffect(1.5)
                    
                    Text("Loading Flashcards...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                }
            } else if let errorMessage = viewModel.errorMessage, viewModel.flashcards.isEmpty {
                // Error State (only if no flashcards available)
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text("Error Loading Flashcards")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color.flashcardBlack)
                    
                    Text(errorMessage)
                        .font(.system(size: 14))
                        .foregroundColor(Color.flashcardGrey)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                    
                    Button(action: {
                        Task {
                            await viewModel.fetchFlashcards()
                        }
                    }) {
                        Text("Retry")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(Color.flashcardPrimary)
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
                        .foregroundColor(Color.flashcardBlack)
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
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 4) {
                HStack(alignment: .center, spacing: 0) {
                    // Back button
                    Button(action: {
                        // Back button action
                    }) {
                        Image("back_button")
                            .font(.system(size: 20, weight: .semibold))
//                            .foregroundColor(Color(hex: "#231F20"))
                            .frame(width: 44, height: 44)
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                    .padding(.leading, 20)
                    
                    Spacer()
                    
                    // Title and subtitle centered
                    VStack(spacing: 4) {
                        Text("Flashcard")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                        
                        Text("Essentials of Fire Fighting, 7th Edition")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(isDarkMode ? Color.flashcardDarkSecondaryText : Color.flashcardGrey)
                    }
                    
                    Spacer()
                    
                    // Dark mode toggle
                    Toggle("", isOn: $isDarkMode)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: Color.flashcardPrimary))
                        .frame(width: 51, height: 31)
                        .padding(.trailing, 20)
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 30)
            
            // Card Type Selector
            HStack() {
                Button(action: {
                    cardType = .definition
                }) {
                    Text("Key Terms")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(cardType == .definition ? .white : (isDarkMode ? Color.flashcardDarkText : Color.flashcardGrey))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(cardType == .definition ? Color.flashcardPrimary : (isDarkMode ? Color.flashcardDarkSecondary : Color.white))
                        .cornerRadius(12)
                }
                .padding(4)
                
                Button(action: {
                    cardType = .keyTerm
                }) {
                    Text("Definitions")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(cardType == .keyTerm ? .white : (isDarkMode ? Color.flashcardDarkText : Color.flashcardGrey))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(cardType == .keyTerm ? Color.flashcardPrimary : (isDarkMode ? Color.flashcardDarkSecondary : Color.white))
                        .cornerRadius(12)
                }
                .padding(4)
            }
            .background(isDarkMode ? Color.flashcardDarkSecondary : Color.white)
            .cornerRadius(16)
            .padding(.horizontal, 20)
            
            // Swipeable Card Stack
            GeometryReader { geometry in
                ZLSwipeableViewSwiftUIWrapper(
                    flashcards: viewModel.flashcards,
                    cardType: cardType,
                    isDarkMode: isDarkMode,
                    currentIndex: $currentIndex,
                    coordinatorRef: $coordinatorRef
                )
                .frame(height: 500)
            }
            .frame(height: 500)
            .zIndex(1)
            
            Spacer()
                .frame(height: 40)
            
            // Add to Study Deck Checkbox
            HStack {
                Button(action: {
                    toggleStudyDeck()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: currentFlashcard?.addToStudyDeck == true ? "checkmark.square.fill" : "square")
                            .font(.system(size: 24))
                            .foregroundColor(currentFlashcard?.addToStudyDeck == true ? Color.flashcardPrimary : (isDarkMode ? Color.flashcardDarkSecondaryText : Color.flashcardGrey))
                        
                        Text("Add to Study Deck")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(isDarkMode ? Color.flashcardDarkText : .black)
                    }
                    .padding(.vertical, 12)
                }
                
                Spacer()
            }
            .padding(.horizontal, 30)
            
            Spacer()
                .frame(height: 10)
            
            // Navigation Buttons
            HStack(spacing: 16) {
                // Previous Button
                Button(action: {
                    handlePreviousButton()
                }) {
                    Text("Previous")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isDarkMode ? Color.flashcardPrimary : .white)
                        .cornerRadius(12)
                }
                
                // Next Button
                Button(action: {
                    handleNextButton()
                }) {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isDarkMode ? Color.flashcardPrimary : .white)
                        .cornerRadius(12)
                       
                }
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 20)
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

#Preview {
    ContentView()
}
