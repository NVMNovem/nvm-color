//
//  RGBAColor.swift
//
//
//  A color type without any UI framework dependency, available on every platform Swift supports.
//

/**
 An sRGB color, independent of SwiftUI, UIKit and AppKit.
 
 The components normally range from **0** to **1.0**. They are stored as given, and only clamped when converting to a **hex** `String`.
 */
public struct RGBAColor: Hashable, Codable, Sendable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double
    
    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }
}

extension RGBAColor {
    public static let black = RGBAColor(red: 0, green: 0, blue: 0)
    public static let white = RGBAColor(red: 1, green: 1, blue: 1)
}

// MARK: - Hex

extension RGBAColor {
    
    /**
     This initializer will convert a valid **hex** `String` (`RRGGBB` or `RRGGBBAA`) to a `RGBAColor`.
     */
    public init?(hex: String?) {
        guard let cleanedHex = hex?.cleanedHex,
              cleanedHex.count == 6 || cleanedHex.count == 8,
              let hexNumber = cleanedHex.scannedHexNumber
        else { return nil }
        
        let rgba = cleanedHex.count == 8 ? hexNumber : (hexNumber << 8) | 0xff
        
        self.init(red: Double((rgba >> 24) & 0xff) / 255,
                  green: Double((rgba >> 16) & 0xff) / 255,
                  blue: Double((rgba >> 8) & 0xff) / 255,
                  alpha: Double(rgba & 0xff) / 255)
    }
    
    /**
     This variable will convert a `RGBAColor` to a **hex** `String`.
     
     - note: The alpha is only included if the color isn't fully opaque. Use **func hex(includeAlpha:)** to choose.
     */
    public var hex: String {
        return hex(includeAlpha: Self.byte(alpha) != 255)
    }
    
    /**
     Convert a `RGBAColor` to a **hex** `String`.
     
     - parameter includeAlpha: Whether the result is `RRGGBBAA` or `RRGGBB`.
     */
    public func hex(includeAlpha: Bool) -> String {
        let components = includeAlpha ? [red, green, blue, alpha] : [red, green, blue]
        return components.map { component in
            let digits = String(Self.byte(component), radix: 16, uppercase: true)
            return digits.count == 1 ? "0" + digits : digits
        }.joined()
    }
    
    private static func byte(_ component: Double) -> Int {
        guard !component.isNaN else { return 0 }
        return Int((Float(min(max(component, 0), 1)) * 255).rounded())
    }
}

// MARK: - Comparing

extension RGBAColor {
    
    /**
     Compare a `RGBAColor` to another `RGBAColor` by allowing a tolerance.
     
     - parameter color: The color to compare itself with.
     - parameter tolerance: A tolerance from **0** to **1.0**, applied to each component.
     - parameter checkAlpha: Whether the alpha is compared too.
     
     - note: The default tolerance is **0.3**.
     */
    public func isEqual(to color: RGBAColor, tolerance: Double = 0.3, checkAlpha: Bool = false) -> Bool {
        return abs(red - color.red) <= tolerance
            && abs(green - color.green) <= tolerance
            && abs(blue - color.blue) <= tolerance
            && (!checkAlpha || abs(alpha - color.alpha) <= tolerance)
    }
}

// MARK: - Theming

extension RGBAColor {
    
    /**
     The theme a color is shown in.
     */
    public enum Theme: Hashable, Sendable {
        case light
        case dark
        
        fileprivate var background: RGBAColor { self == .dark ? .black : .white }
        fileprivate var foreground: RGBAColor { self == .dark ? .white : .black }
    }
    
    /**
     Checks whether or not the color is too close to the background of the `Theme`: black if dark, white if light.
     */
    public func isAffectedBy(theme: Theme, tolerance: Double = 0.3) -> Bool {
        return isEqual(to: theme.background, tolerance: tolerance)
    }
    
    /**
     Get a color that is visible in the `Theme`.
     
     - parameter theme: The current theme.
     - parameter replacingColor: An optional color that will be returned if the color is too close to the background.
     - parameter tolerance: A tolerance from **0** to **1.0**. Default is **0.3**.
     
     - note: If there is no `replacingColor`, or it is too close to the background as well, white is returned for a dark theme and black for a light theme.
     */
    public func themedColor(_ theme: Theme, replacingColor: RGBAColor? = nil, tolerance: Double = 0.3) -> RGBAColor {
        guard isAffectedBy(theme: theme, tolerance: tolerance) else { return self }
        guard let replacingColor = replacingColor,
              !replacingColor.isAffectedBy(theme: theme, tolerance: tolerance)
        else { return theme.foreground }
        return replacingColor
    }
}
