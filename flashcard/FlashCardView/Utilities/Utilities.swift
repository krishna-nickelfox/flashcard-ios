//
//  Utilities.swift
//  
//
//  Created by Vaibhav Parmar on 25/07/23.
//

import Foundation
import UIKit

enum FlashCardHeaderButtonType {
    
    case unselect, selectAll, enableSelection, selectChapters

    var buttonTitle: String {
        
        switch self {
        case .unselect:
            return FlashCardConstant.unSelectAll
        case .selectAll, .enableSelection:
            return FlashCardConstant.selectAll
        case .selectChapters:
            return FlashCardConstant.selectChapters
        }
    }
    
}

final class FlashcardHeaderCellModel {
    
    var totalCount: String
    var selectedCount: String
    var type: FlashCardHeaderButtonType?
    
    init(totalCount: String,
         selectedCount: Int,
         type: FlashCardHeaderButtonType?) {
        self.totalCount = totalCount
        self.selectedCount = selectedCount == 0 ? "" : "\(selectedCount) " + FlashCardConstant.selected
        self.type = type
    }
    
}

class TableViewCell: UITableViewCell {
    
    var row = 0
    var indexPath : IndexPath?
    var item: Any? {
        didSet {
            self.configure(self.item)
        }
    }
    
    weak var delegate: NSObjectProtocol?

    func configure(_ item: Any?) {
    }

}


class TableHeaderFooterView: UITableViewHeaderFooterView {

    var item: Any? {
        didSet {
            self.configure(self.item)
        }
    }

    weak var delegate: NSObjectProtocol?

    func configure(_ item: Any?) {

    }
    
}

// MARK: - HeightProvider
protocol HeightProvider {
    var height: CGFloat { get }
}

// MARK: - ReuseIdentifierProvider
protocol ReuseIdentifierProvider {
    var reuseIdentifier: String { get }
}

// MARK: - StaticReuseIdentifierProvider
protocol StaticReuseIdentifierProvider {
    static var reuseIdentifier: String { get }
}

// MARK: - NibNameProvider
protocol NibNameProvider {
    static var nibName: String { get }
}

// MARK: - SegueIdentifierProvider
protocol SegueIdentifierProvider {
    var segueIdentifier: String { get }
}

extension UIView: NibNameProvider {
    static var nibName: String { return String(describing: self).components(separatedBy: ".").last! }
}

extension UIView: StaticReuseIdentifierProvider {
    static var reuseIdentifier: String { return String(describing: self).components(separatedBy: ".").last! }
}

extension UICollectionView {
    func registerCell<T: NibNameProvider & StaticReuseIdentifierProvider>(_ cellType: T.Type) {
        self.register(UINib(nibName: cellType.nibName, bundle: Bundle.main), forCellWithReuseIdentifier: cellType.reuseIdentifier)
    }
    
    func registerHeader<T: NibNameProvider & StaticReuseIdentifierProvider>(_ headerType: T.Type) {
        self.register(
            UINib(nibName: headerType.nibName, bundle: Bundle.main),
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: headerType.reuseIdentifier)
    }
    
    func registerFooter<T: NibNameProvider & StaticReuseIdentifierProvider>(_ headerType: T.Type) {
        self.register(
            UINib(nibName: headerType.nibName, bundle: Bundle.main),
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter,
            withReuseIdentifier: headerType.reuseIdentifier)
    }
    
    func dequeueCell<T: NibNameProvider & StaticReuseIdentifierProvider>(_ headerType: T.Type, for indexPath: IndexPath) -> T {
        let cell = self.dequeueReusableCell(withReuseIdentifier: headerType.reuseIdentifier, for: indexPath) as! T
        return cell
    }
}
extension UITableView {
    func registerCell<T: NibNameProvider & StaticReuseIdentifierProvider>(_ cellType: T.Type) {
        self.register(UINib(nibName: cellType.nibName, bundle: Bundle.main), forCellReuseIdentifier: cellType.reuseIdentifier)
    }
    
    func registerHeaderFooter<T: NibNameProvider & StaticReuseIdentifierProvider>(_ headerType: T.Type) {
        self.register(UINib(nibName: headerType.nibName, bundle: Bundle.main), forHeaderFooterViewReuseIdentifier: headerType.reuseIdentifier)
    }
    
    func dequeueCell<T: NibNameProvider & StaticReuseIdentifierProvider>(_ headerType: T.Type, for indexPath: IndexPath) -> T {
        let cell = self.dequeueReusableCell(withIdentifier: headerType.reuseIdentifier, for: indexPath) as! T
        return cell
    }
    
}

class ChapterHeaderCellModel {
    
    var totalCount: String
    var selectedCount: String
    var type: FlashCardHeaderButtonType?
    
    init(totalCount: String,
         selectedCount: Int,
         type: FlashCardHeaderButtonType?) {
        self.totalCount = totalCount
        self.selectedCount = selectedCount == 0 ? "" : "\(selectedCount) " + FlashCardConstant.selected
        self.type = type
    }
    
}

class SectionModel {
    
    var headerModel: Any?
    var cellModels: [Any] = []
    var footerModel: Any?
    
    init(headerModel: Any? = nil,
         cellModels: [Any] = [],
         footerModel: Any? = nil) {
        self.headerModel = headerModel
        self.cellModels = cellModels
        self.footerModel = footerModel
    }
}

extension String {
    
    func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect,
                                            options: .usesLineFragmentOrigin,
                                            attributes: [NSAttributedString.Key.font: font],
                                            context: nil)

        return ceil(boundingBox.height)
    }

    func width(withConstrainedHeight height: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: .greatestFiniteMagnitude,
                                    height: height)
        let boundingBox = self.boundingRect(with: constraintRect,
                                            options: .usesLineFragmentOrigin,
                                            attributes: [NSAttributedString.Key.font:
                                                            font], context: nil)

        return ceil(boundingBox.width)
    }
    
}
