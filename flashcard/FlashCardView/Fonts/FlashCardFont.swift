//
//  FlashcardFonts.swift
//  FlashCard
//
//  Created by Nickelfox on 21/07/23.
//  Copyright © 2023 Nickelfox. All rights reserved.
//

import Foundation

enum FlashCardFont: FontProvider {
    
    case p1, p2, p3, p4, p5, p6, p7, p8, p12, p13, p14, p24
    case h1, h2, h3, h4, h16, h14, h24
    case m1, m2, m3, m4, m6, m7, m8, m9, m10, m14, m16
    
    var name: String {
        switch self {
        case .p7, .p8, .h1, .h2, .h3, .h14, .h24, .h4:
            return "OpenSans-SemiBold"
        case .p1, .p2, .p3, .p4, .p5, .p6, .p12, .p13, .p14, .p24, .h16:
            return "OpenSans-Regular"
        case .m1, .m4, .m6, .m8, .m9, .m10:
            return "OpenSans-Bold"
        case .m2:
            return "OpenSans-Bold"
        case .m3, .m7, .m14, .m16:
            return "OpenSans-Regular"
        }
    }
    
    var fontSizeIPhone: CGFloat {
        switch self {
        case .m7:
            return 6
        case .p7, .p12, .h2, .p3:
            return 12
        case .p13:
            return 13
        case .p2, .p6, .p8, .h3, .m3, .m10, .m8, .h14, .m14, .p14:
            return 14
        case .h1, .h4, .p1, .p5, .m4, .h16, .m16:
            return 16
        case .p4, .m2, .m6:
            return 18
        case .p24, .m1, .h24:
            return 24
        case .m9:
            return 26
        }
    }
    
    var fontSizeIPad: CGFloat {
        switch self {
        case .m7:
            return 8
        case .p12:
            return 12
        case .p13:
            return 13
        case .p7, .h14, .m14, .p14:
            return 14
        case .p1, .m3, .m10, .h16, .p8, .m8, .m16:
            return 16
        case .h2, .h4, .p3, .p2, .h3, .m4, .p6, .p4:
            return 18
        case .h1, .p5, .m2, .m6:
            return 20
        case .m1, .m9:
            return 26
        case .p24, .h24:
            return 24
        }
    }
}
