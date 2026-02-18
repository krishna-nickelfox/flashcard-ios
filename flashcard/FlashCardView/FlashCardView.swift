//
//  FlashCardView.swift
//  FlashCard
//
//  Created by Akanksha Trivedi on 14/07/23.
//  Copyright © 2023 Nickelfox. All rights reserved.
//
import Foundation
import UIKit
//import FLUtilities

protocol FlashCardViewProtocol: AnyObject {
    func didTapNextButton()
    func didTapPreviousButton()
}

private let innerViewHeight: CGFloat = 140
private let revealButtonHeight: CGFloat = 48

private let iPhone8PlusHeight: CGFloat = 736
private let chapterNameLabelMaxWidth: CGFloat = 220

class FlashCardView: UIView {
    
    @IBOutlet weak var chapterView: UIView!
    @IBOutlet weak var chapterNumber: UILabel!
    @IBOutlet weak var chapterName: UILabel!
    
    @IBOutlet weak var previousButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var innerView: UIView!
    
    @IBOutlet weak var wordLabel: UILabel!
    @IBOutlet weak var wordView: UIView!
    @IBOutlet weak var revealWordButton: UIButton!
    @IBOutlet weak var hideWordButton: UIButton!
    @IBOutlet weak var revealWordButtonHeightConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var meaningTextView: UITextView!
    @IBOutlet weak var hideMeaningButton: UIButton!
    @IBOutlet weak var meaningView: UIView!
    @IBOutlet weak var revealMeaningButtonView: UIView!

    @IBOutlet weak var hideWordButtonView: UIView!
    
    
    @IBOutlet weak var topSpacerView: UIView!
    @IBOutlet weak var bottomSpacerView: UIView!
    @IBOutlet weak var wordAndMeaningView: UIView!
    
    @IBOutlet weak var textView: UITextView!
    
    @IBOutlet weak var hideButtonLineView: UIView!
    
    
    weak var delegate: FlashCardViewProtocol?
    var wordMeaning: WordMeaning?
    var cardType: FlashCardType
    var isDarkMode: Bool = false
    
    required init(frame: CGRect,
                  wordMeaning: WordMeaning,
                  cardType: FlashCardType,
                  hidePreviousButton: Bool,
                  isDarkMode: Bool = false) {
        self.wordMeaning = wordMeaning
        self.cardType = cardType
        self.isDarkMode = isDarkMode
        super.init(frame: frame)
        self.commonInit()
        self.initialSetup()
    }
    
    func initialSetup() {
        self.setup()
        
        // Update colors based on dark mode
        self.topSpacerView.backgroundColor = isDarkMode ? FlashcardColor.darkCardBackground : UIColor(hexString: "#FFFFFF")
        self.bottomSpacerView.backgroundColor = isDarkMode ? FlashcardColor.darkCardBackground : UIColor(hexString: "#FFFFFF")
        self.wordAndMeaningView.backgroundColor = isDarkMode ? FlashcardColor.darkCardBackground : UIColor(hexString: "#FFFFFF")
        self.meaningView.backgroundColor = isDarkMode ? UIColor(hexString: "#636466") : UIColor(hexString: "#FAFAFA")
        self.wordView.backgroundColor = isDarkMode ? FlashcardColor.darkCardBackground : UIColor(hexString: "#FFFFFF")
        self.textView.textColor = isDarkMode ? .white : UIColor(hexString: "#636466")
        self.meaningView.cornerRadius = 8
        self.innerView.cornerRadius = 8
        self.hideMeaningButton.cornerRadius = 12
        self.hideMeaningButton.backgroundColor = FlashcardColor.lightPinkColor
        self.hideMeaningButton.setTitleColor(FlashcardColor.primaryColor, for: .normal)
        
        // Add icon to reveal button - eye for reveal, eye_slash for hide
        if let iconImage = UIImage(named: "eye") {
            self.hideMeaningButton.setImage(iconImage.withRenderingMode(.alwaysTemplate), for: .normal)
            self.hideMeaningButton.tintColor = FlashcardColor.primaryColor
            self.hideMeaningButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)
            self.hideMeaningButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
        }
        
        self.revealWordButton.cornerRadius = 12

        self.chapterNumber.setFont(FlashCardFont.h14)
        self.chapterName.setFont(FlashCardFont.p12)
        self.wordLabel.setFont(FlashCardFont.h24)
        self.wordLabel.textColor = isDarkMode ? FlashcardColor.darkTextColor : UIColor(hexString: "#000000")
        self.meaningTextView.setFont(FlashCardFont.p14)
        self.meaningTextView.textColor = isDarkMode ? FlashcardColor.darkTextColor : UIColor(hexString: "#000000")
        self.hideWordButton.setFont(FlashCardFont.h14)
        self.hideWordButton.setTitleColor(FlashcardColor.primaryColor, for: .normal)
        self.hideButtonLineView.backgroundColor = FlashcardColor.primaryColor
        self.hideMeaningButton.setFont(FlashCardFont.h14)
        self.revealWordButton.setFont(FlashCardFont.h14)
        self.hideWordButton.setTitle(FlashCardConstant.hideWord, for: .normal)
        self.hideMeaningButton.setTitle(FlashCardConstant.revealMeaning, for: .normal)
        self.revealWordButton.titleLabel?.numberOfLines = 0
        self.revealWordButton.titleLabel?.textAlignment = .center
        self.revealWordButton.titleLabel?.adjustsFontSizeToFitWidth = true
        self.updateRevealButton(isSelected: false)
        self.previousButton.setTitle(FlashCardConstant.previous, for: .normal)
        self.nextButton.setTitle(FlashCardConstant.next, for: .normal)
        
        // Hide navigation buttons - they will be in ContentView
        self.previousButton.isHidden = true
        self.nextButton.isHidden = true
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.updateMeaningTextHeight(notification:)),
                                               name: .flashcardMeaningTextHeightAdjustment,
                                               object: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        self.chapterView.cornerRadius = 16
        self.chapterView.borderWidth = 1
        self.chapterView.borderColor = FlashcardColor.primaryColor
        self.chapterView.backgroundColor = .white
    }
    
    private func commonInit() {
        if let viewToAdd = Bundle.main.loadNibNamed("FlashCardView",
                                                      owner: self,
                                                      options: nil),
           let contentView = viewToAdd.first as? UIView {
            addSubview(contentView)
            contentView.frame = self.bounds
            contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        }
    }
    
    func setup() {
        layer.shadowColor = isDarkMode ? UIColor.black.cgColor : UIColor.white.cgColor
        layer.shadowOpacity = 0.25
        layer.shadowOffset = CGSize(width: 0, height: 1.5)
        layer.shadowRadius = 4.0
        layer.shouldRasterize = true
        layer.rasterizationScale = UIScreen.main.scale
        layer.cornerRadius = 12
        self.outerView.backgroundColor = isDarkMode ? FlashcardColor.darkCardBackground : UIColor(hexString: "#FFFFFF")
        self.outerView.borderWidth = 1
        self.outerView.borderColor = isDarkMode ? FlashcardColor.darkCardBackground : FlashcardColor.offWhiteColor
        self.outerView.cornerRadius = 16
        self.hideMeaningButton.setFont(FlashCardFont.h14)
        self.wordLabel.text = self.wordMeaning?.word
        self.meaningTextView.text = self.wordMeaning?.meaning
        self.chapterName.text = self.wordMeaning?.chapterName
        self.chapterName.textColor = FlashcardColor.darkBackground
         
        let chapterNameHeight = self.chapterName.bounds.height
        if UIDevice.current.userInterfaceIdiom == .phone,
           let width = self.chapterName.text?.width(
            withConstrainedHeight: chapterNameHeight,
            font: AppFont.getFont(fontType: FlashCardFont.p12)) {
            self.chapterName.numberOfLines = width > chapterNameLabelMaxWidth ? 2 : 1
        }
        
        // Format chapter number as "FIREFIGHTER 1: CHAPTER X"
        if let chapterId = self.wordMeaning?.chapterId {
            self.chapterNumber.text = "FIREFIGHTER 1: CHAPTER \(chapterId)"
        } else {
            self.chapterNumber.text = self.wordMeaning?.chapterNumber
        }
        self.chapterNumber.textColor = FlashcardColor.black231F20
        self.wordView.isHidden = self.cardType == .keyTerm
        self.wordLabel.isHidden = self.cardType == .definition
        self.hideMeaningButton.isHidden = self.cardType == .definition
        self.revealMeaningButtonView.isHidden = self.cardType == .definition
        
        self.meaningTextView.text = self.wordMeaning?.meaning
        self.wordLabel.text = self.wordMeaning?.word
        switch self.cardType {
        case .keyTerm:
            self.meaningTextView.isHidden = true
        case .definition:
            self.meaningTextView.text = self.wordMeaning?.meaning
            self.enableScroll(true)
        }
        
        self.revealWordButton.titleEdgeInsets = UIEdgeInsets(top: 5.0,
                                                         left: 5.0,
                                                         bottom: 5.0,
                                                         right: 5.0)
        self.wordView.addSubview(self.revealWordButton)
    }
    
    fileprivate func setCardToInitialState() {
        delay(0.5) {
            switch self.cardType {
            case .keyTerm:
                self.hideMeaningButton.setFont(FlashCardFont.h14)
                self.hideMeaningButton.isSelected = false
                self.hideMeaningButton.setTitle(FlashCardConstant.revealMeaning, for: .normal)
                self.meaningTextView.isHidden = true
                self.meaningTextView.text = ""
                self.enableScroll(false)
            case .definition:
                self.meaningTextView.isHidden = false
                self.meaningTextView.text = self.wordMeaning?.meaning
                self.hideWordButtonView.isHidden = true
                self.revealWordButton.isSelected = false
                self.revealWordButton.setTitle(FlashCardConstant.revealWord, for: .normal)
                self.revealWordButton.backgroundColor = FlashcardColor.primaryColor
                self.enableScroll(true)
            }
        }
    }
    
    @IBAction func previousButtonAction(_ sender: UIButton) {
        self.delegate?.didTapPreviousButton()
        self.setCardToInitialState()
    }
    
    @IBAction func nextButtonAction(_ sender: UIButton) {
        self.delegate?.didTapNextButton()
        self.setCardToInitialState()
    }
    
    @IBAction func hideMeaningButtonAction(_ sender: UIButton) {
        self.hideMeaningButton.setFont(FlashCardFont.h14)
        let text = sender.isSelected ? FlashCardConstant.revealMeaning : FlashCardConstant.hideMeaning
        self.hideMeaningButton.setTitle(text, for: .normal)
        sender.isSelected = !sender.isSelected
        
        // Update icon based on state
        let iconName = sender.isSelected ? "eye_slash" : "eye"
        if let iconImage = UIImage(named: iconName) {
            self.hideMeaningButton.setImage(iconImage.withRenderingMode(.alwaysTemplate), for: .normal)
            self.hideMeaningButton.tintColor = FlashcardColor.primaryColor
        }
        
        if sender.isSelected {
            self.meaningTextView.isHidden = false
            self.meaningTextView.text = self.wordMeaning?.meaning
            self.enableScroll(true)
            // Update button styling for revealed state
            self.hideMeaningButton.backgroundColor = FlashcardColor.lightPinkColor
            self.hideMeaningButton.setTitleColor(FlashcardColor.primaryColor, for: .normal)
        } else {
            self.meaningTextView.text = ""
            self.meaningTextView.isHidden = true
            self.enableScroll(false)
            // Update button styling for hidden state
            self.hideMeaningButton.backgroundColor = FlashcardColor.lightPinkColor
            self.hideMeaningButton.setTitleColor(FlashcardColor.primaryColor, for: .normal)
        }
    }
    
    @IBAction func revealWordButtonAction(_ sender: UIButton) {
        self.updateRevealButton(isSelected: !sender.isSelected)
    }
    
    @IBAction func hideWordButton(_ sender: UIButton) {
        self.updateRevealButton(isSelected: false)
    }
 
    private func updateRevealButton(isSelected: Bool) {

        func updateHeight(for text: String) {
            let maxHeight = max(
                text.height(
                    withConstrainedWidth: self.revealWordButton.bounds.width,
                    font: AppFont.getFont(fontType: FlashCardFont.h4)
                ),
                revealButtonHeight
            )

            let textHeight = text.height(
                withConstrainedWidth: self.revealWordButton.bounds.width,
                font: AppFont.getFont(fontType: FlashCardFont.h4)
            )

            self.revealWordButtonHeightConstraint.constant = maxHeight
            if textHeight == maxHeight {
                self.revealWordButtonHeightConstraint.constant += 10
            }
        }

        self.hideWordButtonView.isHidden = !isSelected

        let text = isSelected
            ? self.wordMeaning?.word ?? ""
            : FlashCardConstant.revealWord

        let backgroundColor = isSelected
            ? (isDarkMode ? FlashcardColor.darkSecondaryBackground : FlashcardColor.offWhiteColor)
            : FlashcardColor.lightPinkColor

        updateHeight(for: text)

        // ✅ Common
        self.revealWordButton.setTitle(text, for: .normal)
        
        // Always show eye icon (only when not selected - reveal state)
        if !isSelected {
            if let iconImage = UIImage(named: "eye") {
                self.revealWordButton.setImage(iconImage.withRenderingMode(.alwaysTemplate), for: .normal)
                self.revealWordButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 0)
                self.revealWordButton.titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
                self.revealWordButton.tintColor = FlashcardColor.primaryColor
            }
        } else {
            // Remove icon when word is revealed
            self.revealWordButton.setImage(nil, for: .normal)
            self.revealWordButton.imageEdgeInsets = .zero
            self.revealWordButton.titleEdgeInsets = .zero
        }

        if isSelected {
            // 🔥 SELECTED STATE (word revealed)
            self.revealWordButton.setTitleColor(isDarkMode ? FlashcardColor.darkTextColor : .black, for: .normal)
            self.revealWordButton.backgroundColor = backgroundColor

            self.revealWordButton.layer.borderColor = isDarkMode ? FlashcardColor.darkTextColor.cgColor : UIColor.black.cgColor
            self.revealWordButton.layer.borderWidth = 1
        } else {
            // 🔥 NORMAL / HIDE STATE (reveal word button)
            self.revealWordButton.setTitleColor(FlashcardColor.primaryColor, for: .normal)
            self.revealWordButton.backgroundColor = backgroundColor

            self.revealWordButton.layer.borderWidth = 0
            self.revealWordButton.layer.borderColor = nil
        }
    }

    
    private func enableScroll(_ enable: Bool) {
        if enable {
            delay(0.1) {
                self.meaningTextView.isScrollEnabled = true
            }
        } else {
            self.meaningTextView.isScrollEnabled = enable
        }
    }
    
    @objc func updateMeaningTextHeight(notification: Notification) {
        self.setCardToInitialState()
    }
}
