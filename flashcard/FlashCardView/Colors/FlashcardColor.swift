//
//  FlashcardColor.swift
//  FlashCard
//
//  Created by Nickelfox on 21/07/23.
//  Copyright © 2023 Nickelfox. All rights reserved.
//

import Foundation
//import FLUtilities
import UIKit

struct FlashcardColor {
    
    static var lightBackground: UIColor {
        return UIColor(hexString: "#F9F4F4")
    }
    
    static var grey636466: UIColor {
        return UIColor(hexString: "636466")
    }
    
    static var secondaryDarkColor: UIColor {
        return UIColor(hexString: "231F20")
    }
    
    static var black231F20: UIColor {
        return UIColor(hexString: "231F20")
    }
    
    static var secondaryGrey: UIColor {
        return UIColor(hexString: "A3A3A3")
    }
    
    static var offWhiteColor: UIColor {
        return UIColor.init(hexString: "FFFFFF").withAlphaComponent(1)
    }
    
    static var primaryColor: UIColor {
        return UIColor(hexString: "B83A3A")
    }
    
    static var lightPinkColor: UIColor {
        return UIColor(hexString: "F5E5E5")
    }
    
    // Dark mode colors
    static var darkBackground: UIColor {
        return UIColor(hexString: "1C1C1E")
    }
    
    static var darkCardBackground: UIColor {
        return UIColor(hexString: "000000")
    }
    
    static var darkSecondaryBackground: UIColor {
        return UIColor(hexString: "2C2C2E")
    }
    
    static var darkTextColor: UIColor {
        return UIColor(hexString: "FFFFFF")
    }
    
    static var darkSecondaryText: UIColor {
        return UIColor(hexString: "A0A0A0")
    }
    
    static var darkDefinitionBackground: UIColor {
        return UIColor(hexString: "3A3A3C")
    }
    
    static var lightGreyBackground: UIColor {
        return UIColor(hexString: "F5F5F5")
    }
    
}
