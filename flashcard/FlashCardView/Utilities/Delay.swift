//
//  Delay.swift
//  flashcard
//
//  Utility function for delayed execution
//

import Foundation

func delay(_ delay: Double, closure: @escaping () -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: closure)
}
