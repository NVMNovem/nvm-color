//
//  RGBAColorExtension.swift
//
//
//  Conversions between RGBAColor and the color types of Apple's UI frameworks.
//

#if canImport(SwiftUI)
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

extension Color {
    
    /**
     This initializer will convert a `RGBAColor` to a `Color`.
     */
    public init(rgba: RGBAColor) {
        self.init(.sRGB, red: rgba.red, green: rgba.green, blue: rgba.blue, opacity: rgba.alpha)
    }
}

#if os(macOS)
extension RGBAColor {
    
    /// Returns **nil** if the color can't be expressed in RGB, like a pattern color.
    internal init?(_ color: NSColor) {
        guard let color = color.usingColorSpace(.deviceRGB) else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.init(red: Double(r), green: Double(g), blue: Double(b), alpha: Double(a))
    }
    
    internal init?(_ color: Color) {
        self.init(NSColor(color))
    }
}
#else
extension RGBAColor {
    
    internal init?(_ color: UIColor) {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        self.init(red: Double(r), green: Double(g), blue: Double(b), alpha: Double(a))
    }
    
    @available(iOS 14.0, *)
    @available(watchOS 7.0, *)
    internal init?(_ color: Color) {
        self.init(UIColor(color))
    }
}
#endif
#endif
