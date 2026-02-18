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
            (isDarkMode ? Color(hex: "#1C1C1E") : Color(hex: "#F9F4F4"))
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                // Loading State
                VStack(spacing: 20) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "#B83A3A")))
                        .scaleEffect(1.5)
                    
                    Text("Loading Flashcards...")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(isDarkMode ? .white : Color(hex: "#231F20"))
                }
            } else if let errorMessage = viewModel.errorMessage, viewModel.flashcards.isEmpty {
                // Error State (only if no flashcards available)
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text("Error Loading Flashcards")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color(hex: "#231F20"))
                    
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
                            .foregroundColor(.white)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(Color(hex: "#B83A3A"))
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
                        .foregroundColor(Color(hex: "#231F20"))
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
                            .foregroundColor(isDarkMode ? .white : Color(hex: "#231F20"))
                        
                        Text("Essentials of Fire Fighting, 7th Edition")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(isDarkMode ? Color(hex: "#A0A0A0") : Color(hex: "#636466"))
                    }
                    
                    Spacer()
                    
                    // Dark mode toggle
                    Toggle("", isOn: $isDarkMode)
                        .labelsHidden()
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "#B83A3A")))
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
                    Text("Definitions")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(cardType == .definition ? .white : (isDarkMode ? Color(hex: "#FFFFFF") : Color(hex: "#636466")))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(cardType == .definition ? Color(hex: "#B83A3A") : (isDarkMode ? Color(hex: "#2C2C2E") : Color.white))
                        .cornerRadius(12)
                }
                .padding(4)
                
                Button(action: {
                    cardType = .keyTerm
                }) {
                    Text("Key Terms")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(cardType == .keyTerm ? .white : (isDarkMode ? Color(hex: "#FFFFFF") : Color(hex: "#636466")))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(cardType == .keyTerm ? Color(hex: "#B83A3A") : (isDarkMode ? Color(hex: "#2C2C2E") : Color.white))
                        .cornerRadius(12)
                }
                .padding(4)
            }
            .background(isDarkMode ? Color(hex: "#2C2C2E") : Color(hex: "#FFFFFF"))
            .cornerRadius(16)
            .padding(.horizontal, 20)
            
            Spacer()
                .frame(height: 25)
            
            // Swipeable Card Stack
            GeometryReader { geometry in
                ZLSwipeableViewWrapper(
                    flashcards: viewModel.flashcards,
                    cardType: cardType,
                    isDarkMode: isDarkMode,
                    currentIndex: $currentIndex,
                    coordinatorRef: $coordinatorRef
                )
                .frame(width: min(geometry.size.width - 40, 350), height: 500)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 500)
            .zIndex(1)
            
            Spacer()
                .frame(height: 20)
            
            // Add to Study Deck Checkbox
            HStack {
                Button(action: {
                    toggleStudyDeck()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: currentFlashcard?.addToStudyDeck == true ? "checkmark.square.fill" : "square")
                            .font(.system(size: 24))
                            .foregroundColor(currentFlashcard?.addToStudyDeck == true ? Color(hex: "#B83A3A") : (isDarkMode ? Color(hex: "#A0A0A0") : Color(hex: "#636466")))
                        
                        Text("Add to Study Deck")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(isDarkMode ? .white : Color(hex: "#000000"))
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
                        .foregroundColor(isDarkMode ? .white : Color(hex: "#B83A3A"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isDarkMode ? Color(hex: "#B83A3A") : .white)
                        .cornerRadius(12)
                }
                
                // Next Button
                Button(action: {
                    handleNextButton()
                }) {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isDarkMode ? .white : Color(hex: "#B83A3A"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isDarkMode ? Color(hex: "#B83A3A") : .white)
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
