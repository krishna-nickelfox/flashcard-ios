//
//  FlashCardSwiftUIView.swift
//  flashcard
//
//  SwiftUI implementation of FlashCardView
//

import SwiftUI

struct FlashCardSwiftUIView: View {
    let wordMeaning: WordMeaning
    let cardType: FlashCardType
    let isDarkMode: Bool
    let isTopCard: Bool
    
    @State private var isMeaningRevealed = false
    @State private var isWordRevealed = false
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // Chapter badge - positioned above the card
                VStack(spacing: 4) {
                    Text(chapterNumberText)
                        .font(.custom("OpenSans-Bold", size: 14))
                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                    
                    Text(wordMeaning.chapterName)
                        .font(.custom("OpenSans-Regular", size: 12))
                        .foregroundColor(isDarkMode ? Color.flashcardDarkSecondaryText : Color.flashcardGrey)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .frame(maxWidth: geometry.size.width * 0.70)
                .background(isDarkMode ? Color.flashcardDarkCard : Color.white)
                .cornerRadius(24)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.flashcardPrimary, lineWidth: isTopCard ? 2 : 0)
                )
                .zIndex(1)
                .offset(y: 30)
                
                // Main card
                ZStack {
                    // Card background
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isDarkMode ? Color.flashcardDarkCard : Color.white)
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 2)
                    
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 60)
                        
                        VStack(alignment: .leading) {
                            if cardType == .keyTerm {
                                // Key Terms mode - show definition in gray box at top
                                ScrollView {
                                    Text(wordMeaning.definition)
                                        .font(.custom("OpenSans-Regular", size: 16))
                                        .foregroundColor(isDarkMode ? Color.flashcardOffWhite : Color.flashcardGrey)
                                        .multilineTextAlignment(.leading)
                                        .lineSpacing(6)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .padding(20)
                                }
                                .frame(minHeight: 0, maxHeight: 180)
                                .fixedSize(horizontal: false, vertical: true)
                                .background(isDarkMode ? Color.flashcardDarkSecondary : Color.flashcardLightGreyBackground)
                                .cornerRadius(12)
                                .scrollBounceBehavior(.basedOnSize)
                                .padding(.horizontal, 30)
                                .padding(.top, 5)
                                
                                Spacer()
                            } else {
                                // Definitions mode
                                if isMeaningRevealed {
                                    // When revealed, show term at top with padding
                                    Text(wordMeaning.keyTerm)
                                        .font(.custom("OpenSans-Bold", size: 20))
                                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(4)
                                        .padding(.horizontal, 40)
                                        .padding(.top, 18)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity)
                                    
                                    Spacer()
                                } else {
                                    // When not revealed, show term centered
                                    Spacer()
                                    
                                    Text(wordMeaning.keyTerm)
                                        .font(.custom("OpenSans-Bold", size: 20))
                                        .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                                        .multilineTextAlignment(.center)
                                        .lineSpacing(4)
                                        .padding(.horizontal, 40)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity)
                                    
                                    Spacer()
                                }
                            }
                        }
                        
                        
                        // Bottom section
                        VStack(spacing: 0) {
                            if cardType == .definition {
                                // For definitions, show reveal/hide meaning button
                                if isMeaningRevealed {
                                    VStack(spacing: 20) {
                                        // Definition in gray box
                                        ScrollView {
                                            Text(wordMeaning.definition)
                                                .font(.custom("OpenSans-Regular", size: 16))
                                                .foregroundColor(isDarkMode ? Color.flashcardOffWhite : Color.flashcardGrey)
                                                .multilineTextAlignment(.leading)
                                                .lineSpacing(6)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .fixedSize(horizontal: false, vertical: true)
                                                .padding(20)
                                        }
                                        .frame(minHeight: 0, maxHeight: 180)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .background(isDarkMode ? Color.flashcardDarkSecondary : Color.flashcardLightGreyBackground)
                                        .cornerRadius(12)
                                        .padding(.bottom, 20)
                                        
                                        // Hide Meaning Button
                                        Button(action: {
                                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                                isMeaningRevealed = false
                                            }
                                        }) {
                                            HStack(spacing: 10) {
                                                Image("eye_slash")
                                                    .renderingMode(.template)
                                                    .foregroundColor(Color.flashcardPrimary)
                                                    .font(.system(size: 18))
                                                
                                                Text("Hide Meaning")
                                                    .font(.custom("OpenSans-SemiBold", size: 15))
                                                    .foregroundColor(Color.flashcardPrimary)
                                            }
                                            .padding(.vertical, 16)
                                            .frame(maxWidth: geometry.size.width * 0.7)
                                            .background(Color.flashcardLightPink)
                                            .cornerRadius(28)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 35)
                                } else {
                                    // Reveal Meaning Button
                                    Button(action: {
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                            isMeaningRevealed = true
                                        }
                                    }) {
                                        HStack(spacing: 10) {
                                            Image("eye")
                                                .renderingMode(.template)
                                                .foregroundColor(Color.flashcardPrimary)
                                                .font(.system(size: 18))
                                            
                                            Text("Reveal Meaning")
                                                .font(.custom("OpenSans-SemiBold", size: 15))
                                                .foregroundColor(Color.flashcardPrimary)
                                        }
                                        .padding(.vertical, 16)
                                        .frame(maxWidth: geometry.size.width * 0.7)
                                        .background(Color.flashcardLightPink)
                                        .cornerRadius(28)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 35)
                                }
                            } else {
                                // For key terms, show reveal/hide word button
                                if isWordRevealed {
                                    VStack(spacing: 20) {
                                        // Word/Term
                                        Text(wordMeaning.keyTerm)
                                            .font(.custom("OpenSans-Bold", size: 20))
                                            .foregroundColor(isDarkMode ? Color.flashcardDarkText : Color.flashcardBlack)
                                            .multilineTextAlignment(.center)
                                            .lineSpacing(4)
                                            .padding(.horizontal, 20)
                                            .padding(.bottom, 5)
                                            .fixedSize(horizontal: false, vertical: true)
                                        
                                        // Hide Word Button
                                        Button(action: {
                                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                                isWordRevealed = false
                                            }
                                        }) {
                                            HStack(spacing: 10) {
                                                Image("eye_slash")
                                                    .renderingMode(.template)
                                                    .foregroundColor(Color.flashcardPrimary)
                                                    .font(.system(size: 18))
                                                
                                                Text("Hide Word")
                                                    .font(.custom("OpenSans-SemiBold", size: 15))
                                                    .foregroundColor(Color.flashcardPrimary)
                                            }
                                            .padding(.vertical, 16)
                                            .frame(maxWidth: geometry.size.width * 0.7)
                                            .background(Color.flashcardLightPink)
                                            .cornerRadius(28)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 35)
                                } else {
                                    // Reveal Word Button
                                    Button(action: {
                                        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                            isWordRevealed = true
                                        }
                                    }) {
                                        HStack(spacing: 10) {
                                            Image("eye")
                                                .renderingMode(.template)
                                                .foregroundColor(Color.flashcardPrimary)
                                                .font(.system(size: 18))
                                            
                                            Text("Reveal Word")
                                                .font(.custom("OpenSans-SemiBold", size: 15))
                                                .foregroundColor(Color.flashcardPrimary)
                                        }
                                        .padding(.vertical, 16)
                                        .frame(maxWidth: geometry.size.width * 0.7)
                                        .background(Color.flashcardLightPink)
                                        .cornerRadius(28)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.bottom, 20)
                                }
                            }
                        }
                    }
                }
                .frame(height: 450)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private var chapterNumberText: String {
        return "FIREFIGHTER 1: CHAPTER \(wordMeaning.chapterId)"
    }
}

// Preview
#Preview {
    VStack(spacing: 20) {
        FlashCardSwiftUIView(
            wordMeaning: WordMeaning(
                id: "1",
                chapterId: 1,
                chapterUuid: "uuid",
                chapterName: "Community Risk Reduction",
                keyTerm: "Smoke Management System",
                definition: "The practice of using mechanical fans to produce airflows and pressure differences across barriers to limit and direct smoke movement."
            ),
            cardType: .keyTerm,
            isDarkMode: false,
            isTopCard: true
        )
    }
    .padding()
    .background(Color.gray.opacity(0.2))
}
