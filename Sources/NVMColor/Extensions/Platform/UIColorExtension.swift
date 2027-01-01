//
//  UIColorExtension.swift
//  
//
//  Created by Damian Van de Kauter on 13/11/2021.
//

#if os(iOS)
import UIKit
import SwiftUI

extension UIColor {
    
    /**
     This initializer  will convert a valid **hex** `String` to a `UIColor`.
     
     - warning: Converting a **hex** to a `UIColor` can cause a slight accuracy loss.
     */
    @available(iOS 14, *)
    public convenience init?(hex: String?) {
        guard let color = Color(hex: hex) else { return nil }
        self.init(color)
    }
    
    /**
     This variable will convert a `UIColor` to a **hex** `String`.
     
     - warning: Converting a `UIColor` to a **hex** can cause a slight accuracy loss.
     */
    public var hex: String? {
        return Color(self).hex
    }
    
    /**
     Compare a `UIColor` to another `UIColor` by allowing a tolerance.
     
     - parameter color: The color to compare itself with.
     - parameter tolerance: A `CGFloat` of a tolerance from **0** to **1.0**.
     
     - note: The default tolerance is **0.3**.
     */
    @available(iOS 14.0, *)
    public func isEqual(to color: UIColor, tolerance: CGFloat = 0.3) -> Bool {
        guard let rgba1 = RGBAColor(self), let rgba2 = RGBAColor(color) else { return false }
        return rgba1.isEqual(to: rgba2, tolerance: Double(tolerance), checkAlpha: true)
    }
}
#endif
