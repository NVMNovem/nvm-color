//
//  ColorExtension.swift
//  
//
//  Created by Damian Van de Kauter on 13/11/2021.
//

#if canImport(SwiftUI)
import SwiftUI

extension Color {
    
    /**
     This initializer  will convert a valid **hex** `String` to a `Color`.
     
     - warning: Converting a **hex** to a `Color` can cause a slight accuracy loss.
     */
    public init?(hex: String?) {
        guard let rgba = RGBAColor(hex: hex) else { return nil }
        self.init(rgba: rgba)
    }
    
    /**
     This variable will convert a `Color` to a **hex** `String`.
     
     - warning: Converting a `Color` to a **hex** can cause a slight accuracy loss.
     */
    public var hex: String? {
        let colorString = "\(self)"
        if let colorHex = colorString.isHex() {
            return colorHex.cleanedHex
        } else {
            var colorArray: [String] = colorString.components(separatedBy: " ")
            if colorArray.count < 3 { colorArray = colorString.components(separatedBy: ", ") }
            if colorArray.count < 3 { colorArray = colorString.components(separatedBy: ",") }
            if colorArray.count < 3 { colorArray = colorString.components(separatedBy: " - ") }
            if colorArray.count < 3 { colorArray = colorString.components(separatedBy: "-") }
            
            colorArray = colorArray.filter { colorElement in
                return (!colorElement.isEmpty) && (String(colorElement).replacingOccurrences(of: ".", with: "").rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil)
            }
            
            let components = colorArray.map { Double($0) ?? 1 }
            
            if (components.count == 3) { //count == 3 no alpha set
                return RGBAColor(red: components[0], green: components[1], blue: components[2]).hex(includeAlpha: false)
            } else if (components.count == 4) { //count == 4 alpha is set
                return RGBAColor(red: components[0], green: components[1], blue: components[2], alpha: components[3]).hex(includeAlpha: true)
            } else {
                return nil
            }
        }
    }
    
    /**
     Compare a `Color` to another `Color` by allowing a tolerance.
     
     - parameter color: The color to compare itself with.
     - parameter tolerance: A `CGFloat` of a tolerance from **0** to **1.0**.
     
     - note: The default tolerance is **0.3**.
     */
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    public func isEqual(to color: Color, tolerance: CGFloat = 0.3, checkAlpha: Bool = false) -> Bool {
        guard let rgba1 = RGBAColor(self), let rgba2 = RGBAColor(color) else { return false }
        return rgba1.isEqual(to: rgba2, tolerance: Double(tolerance), checkAlpha: checkAlpha)
    }
    
    /**
     This variable will convert a `Color` to a themed `Color`.
     If the input color is close to black or white, it will return `Color.primary`.
     
     - note: Comparison is calculated with a **0.3** tolerance.
     - warning: This does not look at the current theme. If you want to look at the current theme, use the **func themedColor()**
     */
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    public var themedColor: Color {
        if ((self.isEqual(to: .black, tolerance: 0.3)) || (self.isEqual(to: .white, tolerance: 0.3))) {
            return Color.primary
        } else {
            return self
        }
    }
    
    /**
     This variable will convert a `Color` to a themed `Color`.
     If the **device theme** is dark, and the input is dark, it will the `replacingColor` or it will return `Color.primary`.
     If the **device theme** is light, and the input is light, it will the `replacingColor` or it will return `Color.primary`.
     
     - parameter colorScheme: Add **@Environment(\.colorScheme) private var colorScheme** to your SwiftUI view and pass it as the parameter.
     - parameter replacingColor: An optional `Color` that will be returned if the color is to close to the themeColor. This color
     - parameter tolerance: An optional `CGFloat` of a tolerance from **0** to **1.0**. Default is **0.3**.
     */
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    public func themedColor(_ colorScheme: ColorScheme, replacingColor: Color? = nil, tolerance: CGFloat = 0.3) -> Color {
        if self.isAffectedBy(colorScheme: colorScheme, tolerance: tolerance) {
            return replacingColor?.fptThemedColor(colorScheme, tolerance: tolerance) ?? Color.primary
        } else {
            return self
        }
    }
    
    /**
     This variable will convert a `Color` to a themed `Color`.
     If the **device theme** is dark, and the input is dark, it will return `Color.primary`.
     If the **device theme** is light, and the input is light, it will return `Color.primary`.
     
     - parameter colorScheme: Add **@Environment(\.colorScheme) private var colorScheme** to your SwiftUI view and pass it as the parameter.
     - parameter tolerance: An optional `CGFloat` of a tolerance from **0** to **1.0**. Default is **0.3**.
     
     - note: This function is only used to validate the replacingColor. FilePrivate use only.
     */
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    fileprivate func fptThemedColor(_ colorScheme: ColorScheme, tolerance: CGFloat = 0.3) -> Color {
        if self.isEqual(to: (colorScheme == .dark) ? .black : .white, tolerance: tolerance, checkAlpha: false) {
            return Color.primary
        } else {
            return self
        }
    }
    
    /**
     Checks wheter or not the `Color` is affected by the current `ColorScheme`
     */
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    public func isAffectedBy(colorScheme: ColorScheme, tolerance: CGFloat = 0.3) -> Bool {
        return self.isEqual(to: (colorScheme == .dark) ? .black : .white, tolerance: tolerance, checkAlpha: false)
    }
}
#endif
