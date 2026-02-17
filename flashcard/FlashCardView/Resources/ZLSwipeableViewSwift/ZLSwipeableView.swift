//
//  ZLSwipeableView.swift
//  ZLSwipeableViewSwiftDemo
//
//  Created by Zhixuan Lai on 4/27/15.
//  Copyright (c) 2015 Zhixuan Lai. All rights reserved.
// swiftlint:disable file_length

import UIKit

// data source
public typealias NextViewHandler = () -> UIView?
public typealias PreviousViewHandler = () -> UIView?

// customization
public typealias AnimateViewHandler = (_ view: UIView, _ index: Int, _ views: [UIView], _ swipeableView: ZLSwipeableView) -> Void
public typealias InterpretDirectionHandler = (_ topView: UIView, _ direction: Direction,
                                              _ views: [UIView], _ swipeableView: ZLSwipeableView) -> (CGPoint, CGVector)
public typealias ShouldSwipeHandler = (_ view: UIView, _ movement: Movement, _ swipeableView: ZLSwipeableView) -> Bool

// delegates
public typealias DidStartHandler = (_ view: UIView, _ atLocation: CGPoint) -> Void
public typealias SwipingHandler = (_ view: UIView, _ atLocation: CGPoint, _ translation: CGPoint) -> Void
public typealias DidEndHandler = (_ view: UIView, _ atLocation: CGPoint) -> Void
public typealias DidSwipeHandler = (_ view: UIView, _ inDirection: Direction, _ directionVector: CGVector) -> Void
public typealias DidCancelHandler = (_ view: UIView) -> Void
public typealias DidTap = (_ view: UIView, _ atLocation: CGPoint) -> Void
public typealias DidDisappear = (_ view: UIView) -> Void

public struct Movement {
    public let location: CGPoint
    public let translation: CGPoint
    public let velocity: CGPoint
}

protocol ZLSwipeableViewDelegate: AnyObject {
    func getPreviousCard() -> UIView?
    func passViewIndexValue(viewIndexValue: Int)
}

// MARK: - Main
open class ZLSwipeableView: UIView {
    
    // MARK: Data Source
    open var numberOfActiveView = UInt(4)
    
    open var nextView: NextViewHandler? {
        didSet {
            loadViews()
        }
    }
    
    open var previousView: PreviousViewHandler?
    
    // Rewinding
    open var history = [UIView]()
    open var numberOfHistoryItem: UInt {
        return UInt(history.count)
    }
    
    // MARK: Customizable behavior
    open var animateView = ZLSwipeableView.defaultAnimateViewHandler()
    open var interpretDirection = ZLSwipeableView.defaultInterpretDirectionHandler()
    open var shouldSwipeView = ZLSwipeableView.defaultShouldSwipeViewHandler()
    open var angle = CGFloat(1.0)
    open var minTranslationInPercent = CGFloat(0.25)
    open var minVelocityInPointPerSecond = CGFloat(750)
    open var allowedDirection = Direction.Horizontal
    open var onlySwipeTopCard = false
    
    // MARK: Delegate
    weak var delegate: ZLSwipeableViewDelegate?
    open var didStart: DidStartHandler?
    open var swiping: SwipingHandler?
    open var didEnd: DidEndHandler?
    open var didSwipe: DidSwipeHandler?
    open var didCancel: DidCancelHandler?
    open var didTap: DidTap? {
        didSet {
            guard didTap != nil else { return }
            // Update all viewManagers to listen for taps
            viewManagers.forEach { view, viewManager in
                viewManager.addTapRecognizer()
            }
        }
    }
    open var didDisappear: DidDisappear?
    open var questionCardCounts: Int = 0
    
    // MARK: Private properties
    /// Contains subviews added by the user.
    fileprivate var containerView = UIView() // It is responsible for holding and managing the card views added to the ZLSwipeableView
    
    /// Contains auxiliary subviews.
    fileprivate var miscContainerView = UIView()
    
    fileprivate var animator: UIDynamicAnimator!
    
    fileprivate var viewManagers = [UIView: ViewManager]()
    
    fileprivate var scheduler = Scheduler()
    
    // MARK: Life cycle
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setup()
    }
    
    fileprivate func setup() {
        addSubview(containerView)
        addSubview(miscContainerView)
        animator = UIDynamicAnimator(referenceView: self)
    }
    
    deinit {
        nextView = nil
        didStart = nil
        swiping = nil
        didEnd = nil
        didSwipe = nil
        didCancel = nil
        didDisappear = nil
    }
    
    override open func layoutSubviews() {
        super.layoutSubviews()
        
        // Update the layout of your view here
        containerView.frame = bounds
        for viewManager in viewManagers.values {
            viewManager.resnapView()
        }
    }
    
    // MARK: Public APIs
    open func topView() -> UIView? {
        return activeViews().first
    }
    
    // top view first
    open func activeViews() -> [UIView] {
        return allViews().filter { view in
            guard let viewManager = viewManagers[view] else { return false }
            if case .swiping = viewManager.state {
                return false
            }
            return true
        }.reversed()
    }
    
    open func loadViews() {
        // when activeViews are < numberOfActiveView i.e 4 in this case
        for _ in UInt(activeViews().count) ..< numberOfActiveView {
            if let nextView = nextView?() {
                insert(nextView, atIndex: 0)
            }
        }
        updateViews()
        
        // Force initial layout for first card
        if activeViews().count > 0 {
            DispatchQueue.main.async {
                self.updateViews()
            }
        }
    }
    
    /// Note:
    /// - Case 1: If we move forward, cards will be added to the history array, and a new card will be created using the nextCardView function on the FlashCardWordMeaningController screen.
    /// - Case 2: If we move backward, new cards will be created using the previousCardView function on the FlashCardWordMeaningController screen.
    ///
    /// The value of viewIndex is updated when cards are fetched from the history array, and the viewIndex value is passed back to flashCardMeaningController to maintain a window of 4 cards.
    
    open func rewind(viewIndex: Int) {
        var viewToBeRewinded: UIView?
        viewToBeRewinded = self.delegate?.getPreviousCard()
        
        // animate the card
        let offset = CGPoint(x: -self.bounds.height*0.3, y: self.bounds.height)
        var transform = CGAffineTransform(translationX: offset.x, y: offset.y)
        transform = transform.rotated(by: -Double.pi/6)
        // for getting view to original position
        transform = transform.translatedBy(x: -offset.x, y: -offset.y)
        viewToBeRewinded?.transform = transform
        guard let view = viewToBeRewinded else { return }
        
        if UInt(activeViews().count) == numberOfActiveView && activeViews().first != nil {
            remove(activeViews().last!)
        }
        insert(view, atIndex: allViews().count)
        updateViews()
    }
    
    open func discardTopCard() {
        guard let topView = topView() else { return }
        remove(topView)
        loadViews()
    }
    
    open func discardViews() {
        guard let topView = topView() else { return }
        remove(topView)
        history.append(topView)
        loadViews()
    }
    
    open func swipeTopView(inDirection direction: Direction) {
        guard let topView = topView() else { return }
        let (location, directionVector) = interpretDirection(topView, direction, activeViews(), self)
        swipeTopView(fromPoint: location, inDirection: directionVector)
    }
    
    open func swipeTopView(fromPoint location: CGPoint, inDirection directionVector: CGVector) {
        guard let topView = topView(), let topViewManager = viewManagers[topView] else { return }
        topViewManager.state = .swiping(location, directionVector)
        swipeView(topView, location: location, directionVector: directionVector)
    }
    
    // MARK: Private APIs
    fileprivate func allViews() -> [UIView] {
        return containerView.subviews
    }
    
    // as soon as views become < numberOfActiveViews(4), this function will be called
    fileprivate func insert(_ view: UIView, atIndex index: Int) {
        guard !allViews().contains(view) else {
            // this view has been schedule to be removed
            guard let viewManager = viewManagers[view] else { return }
            viewManager.state = viewManager.snappingStateAtContainerCenter()
            return
        }
        
        let viewManager = ViewManager(view: view, containerView: containerView,
                                      index: index,
                                      miscContainerView: miscContainerView,
                                      animator: animator, swipeableView: self)
        viewManagers[view] = viewManager
    }
    
    fileprivate func remove(_ view: UIView) {
        guard allViews().contains(view) else { return }
        
        viewManagers.removeValue(forKey: view)
        self.didDisappear?(view)
    }
    
    open func updateViews() {
        let activeViews = self.activeViews()
        let inactiveViews = allViews().arrayByRemoveObjectsInArray(activeViews)
        
        for view in inactiveViews {
            view.isUserInteractionEnabled = false
        }
        
        guard let gestureRecognizers = activeViews.first?.gestureRecognizers, gestureRecognizers.filter({ gestureRecognizer in
            gestureRecognizer.state != .possible }).isEmpty
        else { return }
        
        for item in 0 ..< activeViews.count {
            let view = activeViews[item]
            view.isUserInteractionEnabled = onlySwipeTopCard ? item == 0 : true
            let shouldBeHidden = item >= Int(numberOfActiveView)
            view.isHidden = shouldBeHidden
            guard !shouldBeHidden else { continue }
            animateView(view, item, activeViews, self)
        }
    }
    
    func swipeView(_ view: UIView, location: CGPoint, directionVector: CGVector) {
        let direction = Direction.fromPoint(CGPoint(x: directionVector.dx, y: directionVector.dy))
        scheduleToBeRemoved(view) { aView in
            !self.containerView.convert(aView.frame, to: nil).intersects(UIScreen.main.bounds)
        }
        didSwipe?(view, direction, directionVector)
        loadViews()
    }
    
    func scheduleToBeRemoved(_ view: UIView, withPredicate predicate: @escaping (UIView) -> Bool) {
        guard allViews().contains(view) else { return }
        history.append(view)
        if UInt(history.count) > questionCardCounts {
            history.removeFirst()
        }
        
        scheduler.scheduleRepeatedly({ () -> Void in
            self.allViews().arrayByRemoveObjectsInArray(self.activeViews()).filter({ view in predicate(view) }).forEach({ view in self.remove(view) })
        }, interval: 0.3) { () -> Bool in
            return self.activeViews().count == self.allViews().count
        }
    }
    
}

// MARK: - Default behaviors
extension ZLSwipeableView {
    
    static func defaultAnimateViewHandler() -> AnimateViewHandler {
        func toRadian(_ degree: CGFloat) -> CGFloat {
            return degree * CGFloat(Double.pi / 180)
        }
        
        func rotateView(_ view: UIView, forDegree degree: CGFloat, duration: TimeInterval, offsetFromCenter offset: CGPoint, swipeableView: ZLSwipeableView, completion: ((Bool) -> Void)? = nil) {
            UIView.animate(withDuration: duration, delay: 0, options: .allowUserInteraction, animations: {
                // update center of view to swipeable view
                view.center = swipeableView.convert(swipeableView.center, from: swipeableView.superview)
                var transform = CGAffineTransform(translationX: offset.x, y: offset.y)
                transform = transform.rotated(by: toRadian(degree))
                // for getting view to original position
                transform = transform.translatedBy(x: -offset.x, y: -offset.y)
                view.transform = transform
            },
                           completion: completion)
        }
        
        return { (view: UIView, index: Int, views: [UIView], swipeableView: ZLSwipeableView) in
            let degree = swipeableView.angle
            let duration = 0.4
            let offset = CGPoint(x: 0, y: swipeableView.bounds.height * 0.3)
            switch index {
            case 0:
                rotateView(view, forDegree: 0, duration: duration, offsetFromCenter: offset, swipeableView: swipeableView)
            case 1:
                rotateView(view, forDegree: degree, duration: duration, offsetFromCenter: offset, swipeableView: swipeableView)
            case 2:
                rotateView(view, forDegree: -degree, duration: duration, offsetFromCenter: offset, swipeableView: swipeableView)
            default:
                rotateView(view, forDegree: 0, duration: duration, offsetFromCenter: offset, swipeableView: swipeableView)
            }
        }
    }
    
    static func defaultInterpretDirectionHandler() -> InterpretDirectionHandler {
        return { (topView: UIView, direction: Direction, views: [UIView], swipeableView: ZLSwipeableView) in
            let programmaticSwipeVelocity = CGFloat(1000)
            let location = CGPoint(x: topView.center.x, y: topView.center.y*0.7)
            var directionVector: CGVector!
            
            switch direction {
            case Direction.Left:
                directionVector = CGVector(dx: -programmaticSwipeVelocity, dy: 0) // -,0 // x,y format
            case Direction.Right:
                directionVector = CGVector(dx: programmaticSwipeVelocity, dy: 0) // +,0
            case Direction.Up:
                directionVector = CGVector(dx: 0, dy: -programmaticSwipeVelocity) // 0,-
            case Direction.Down:
                directionVector = CGVector(dx: 0, dy: programmaticSwipeVelocity) // 0,+
            default:
                directionVector = CGVector(dx: 0, dy: 0)
            }
            
            return (location, directionVector)
        }
    }
    
    static func defaultShouldSwipeViewHandler() -> ShouldSwipeHandler {
        return { (view: UIView, movement: Movement, swipeableView: ZLSwipeableView) -> Bool in
            let translation = movement.translation
            let velocity = movement.velocity
            let bounds = swipeableView.bounds
            let minTranslationInPercent = swipeableView.minTranslationInPercent
            let minVelocityInPointPerSecond = swipeableView.minVelocityInPointPerSecond
            let allowedDirection = swipeableView.allowedDirection
            
            func areTranslationAndVelocityInTheSameDirection() -> Bool {
                return CGPoint.areInSameTheDirection(translation, p2: velocity)
            }
            
            func isDirectionAllowed() -> Bool {
                return Direction.fromPoint(translation).intersection(allowedDirection) != .None
            }
            
            func isTranslationLargeEnough() -> Bool {
                return abs(translation.x) > minTranslationInPercent * bounds.width || abs(translation.y) > minTranslationInPercent * bounds.height
            }
            
            func isVelocityLargeEnough() -> Bool {
                return velocity.magnitude > minVelocityInPointPerSecond
            }
            
            return isDirectionAllowed() && areTranslationAndVelocityInTheSameDirection() && (isTranslationLargeEnough() || isVelocityLargeEnough())
        }
    }
    
}

// MARK: - Helper extensions
public func * (lhs: CGPoint, rhs: CGFloat) -> CGPoint {
    return CGPoint(x: lhs.x * rhs, y: lhs.y * rhs)
}

extension CGPoint {
    
    init(vector: CGVector) {
        self.init(x: vector.dx, y: vector.dy)
    }
    
    var normalized: CGPoint {
        return CGPoint(x: x / magnitude, y: y / magnitude)
    }
    
    var magnitude: CGFloat {
        return CGFloat(sqrtf(powf(Float(x), 2) + powf(Float(y), 2)))
    }
    
    static func areInSameTheDirection(_ p1: CGPoint, p2: CGPoint) -> Bool {
        
        func signNum(_ number: CGFloat) -> Int {
            return (number < 0.0) ? -1 : (number > 0.0) ? +1 : 0
        }
        
        return signNum(p1.x) == signNum(p2.x) && signNum(p1.y) == signNum(p2.y)
    }
    
}

extension CGVector {
    
    init(point: CGPoint) {
        self.init(dx: point.x, dy: point.y)
    }
    
}

extension Array where Element: Equatable {
    
    func arrayByRemoveObjectsInArray(_ array: [Element]) -> [Element] {
        return Array(self).filter { element in !array.contains(element) }
    }
    
}
