import XCTest
import NVMColor

final class RGBAColorTests: XCTestCase {
    
    func testFromHex() throws {
        XCTAssertEqual(RGBAColor(hex: "#FF0000"), RGBAColor(red: 1, green: 0, blue: 0))
        XCTAssertEqual(RGBAColor(hex: "0000ff00"), RGBAColor(red: 0, green: 0, blue: 1, alpha: 0))
        XCTAssertNil(RGBAColor(hex: nil))
        XCTAssertNil(RGBAColor(hex: ""))
        XCTAssertNil(RGBAColor(hex: "FFF"))
        XCTAssertNil(RGBAColor(hex: "ZZZZZZ"))
    }
    
    func testToHex() throws {
        XCTAssertEqual(RGBAColor(hex: "159F84")?.hex, "159F84")
        XCTAssertEqual(RGBAColor(hex: "804C19BF")?.hex, "804C19BF")
        XCTAssertEqual(RGBAColor.black.hex(includeAlpha: true), "000000FF")
        XCTAssertEqual(RGBAColor(hex: "804C19BF")?.hex(includeAlpha: false), "804C19")
    }
    
    func testEveryByteRoundTrips() throws {
        for byte in 0...255 {
            let color = RGBAColor(red: Double(byte) / 255, green: 0, blue: 0)
            XCTAssertEqual(RGBAColor(hex: color.hex), color)
        }
    }
    
    func testOutOfRangeComponentsAreClamped() throws {
        XCTAssertEqual(RGBAColor(red: -1, green: 2, blue: .nan, alpha: .infinity).hex, "00FF00")
    }
    
    func testComparison() throws {
        let color = RGBAColor(red: 0.5, green: 0.5, blue: 0.5)
        XCTAssertTrue(color.isEqual(to: RGBAColor(red: 0.7, green: 0.3, blue: 0.5)))
        XCTAssertFalse(color.isEqual(to: RGBAColor(red: 0.7, green: 0.3, blue: 0.5), tolerance: 0.1))
        XCTAssertFalse(RGBAColor.white.isEqual(to: .black))
    }
    
    func testComparisonWithAlpha() throws {
        let transparent = RGBAColor(red: 0, green: 0, blue: 0, alpha: 0)
        XCTAssertTrue(transparent.isEqual(to: .black))
        XCTAssertFalse(transparent.isEqual(to: .black, checkAlpha: true))
    }
    
    func testThemedColor() throws {
        let dark = RGBAColor(hex: "2E3240")!
        let red = RGBAColor(hex: "FF0000")!
        XCTAssertEqual(dark.themedColor(.light), dark)
        XCTAssertEqual(dark.themedColor(.dark), .white)
        XCTAssertEqual(dark.themedColor(.dark, replacingColor: red), red)
        XCTAssertEqual(dark.themedColor(.dark, replacingColor: .black), .white)
        XCTAssertEqual(RGBAColor.white.themedColor(.light), .black)
    }
}
