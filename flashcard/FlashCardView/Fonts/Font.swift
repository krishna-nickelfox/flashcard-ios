//
//  Font.swift
//  
//
//  Created by Vaibhav Parmar on 25/07/23.
//

import UIKit

struct AppFont {
    
    private static func getFontInternal(name: String,
                                        iPhoneSize: CGFloat,
                                        iPadSize: CGFloat) -> UIFont {
        let defaultFont = UIFont.systemFont(ofSize: UIFont.systemFontSize)
        switch UIDevice.current.userInterfaceIdiom {
        case .pad:
            return UIFont(name: name, size: iPadSize) ?? defaultFont
        default:
            return UIFont(name: name, size: iPhoneSize) ?? defaultFont
        }
    }
    
    static func getFont(fontType: FontProvider) -> UIFont {
        AppFont.getFontInternal(name: fontType.name,
                                iPhoneSize: fontType.fontSizeIPhone,
                                iPadSize: fontType.fontSizeIPhone)
    }
    
}

public protocol FontProvider {
    var name: String { get }
    var fontSizeIPhone: CGFloat { get }
    var fontSizeIPad: CGFloat { get }
}

enum FontType: FontProvider {
    
    case h1, h2, p1, p2, p3, p4, p5, p6,h3, p7, p8, m1, m2, m3, m4, m6, m7, m8, m9, m10
    var name: String {
        switch self {
        case .h1, .h2, .h3, .p7, .p8:
            return "OpenSans-SemiBold"
        case .p1, .p2, .p3, .p4, .p5, .p6:
            return "OpenSans-Regular"
        case .m1, .m4, .m6, .m8, .m9 , .m10:
            return "OpenSans-Bold"
        case .m2:
            return "OpenSans-Bold"
        case .m3, .m7:
            return "OpenSans-Regular"
        }
    }
    
    var fontSizeIPhone: CGFloat {
        switch self {
        case .h1:
            return 16
        case .h2, .p3:
            return 12
        case .p2, .h3:
            return 14
        case .p1:
            return 16
        case .p4:
            return 18
        case .p5:
            return 16
        case .p6:
            return 14
        case .p7:
            return 12
        case .p8:
            return 14
        case .m1:
            return 24
        case  .m2:
            return 18
        case .m3, .m10:
            return 14
        case .m4:
            return 16
        case .m6:
            return 18
        case .m7:
            return 6
        case .m8:
            return 14
        case .m9:
            return 26
        }
    }
    
    var fontSizeIPad: CGFloat {
        switch self {
        case .h1:
            return 20
        case .h2, .p3:
            return 18
        case .p2, .h3:
            return 18
        case .p1:
            return 16
        case .p4:
            return 18
        case .p5:
            return 20
        case .p6:
            return 18
        case .p7:
            return 14
        case .p8:
            return 16
        case .m1:
            return 26
        case .m2:
            return 20
        case .m3, .m10:
            return 16
        case .m4:
            return 18
        case .m6:
            return 20
        case .m7:
            return 8
        case .m8:
            return 16
        case .m9:
            return 26
        }
    }
}
