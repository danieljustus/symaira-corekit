import SwiftUI
import XCTest

@testable import SymairaTheme

/// The drawable-scale policy and its effect on the frame the shader receives.
@MainActor
final class TopoDrawableScaleTests: XCTestCase {
    func testTelevisionAlwaysDrawsAtScaleOne() {
        for screenScale in [CGFloat(1), 2, 3] {
            XCTAssertEqual(
                TopoDrawableScale.scale(idiom: .television, screenScale: screenScale), 1,
                "tvOS composites a 1920x1080 drawable over the 4K panel")
        }
    }

    func testStandardKeepsTheNativeScale() {
        XCTAssertEqual(TopoDrawableScale.scale(idiom: .standard, screenScale: 3), 3)
        XCTAssertEqual(TopoDrawableScale.scale(idiom: .standard, screenScale: 2), 2)
        XCTAssertEqual(TopoDrawableScale.scale(idiom: .standard, screenScale: 1), 1)
    }

    func testUnknownScreenScaleFallsBackToOne() {
        XCTAssertEqual(TopoDrawableScale.scale(idiom: .standard, screenScale: 0), 1)
        XCTAssertEqual(TopoDrawableScale.scale(idiom: .standard, screenScale: -2), 1)
    }

    /// The drawable scale only changes the raster resolution: the shader still
    /// gets the same surface size in Symaira units, and its uniform maps those
    /// units onto the smaller drawable.
    func testDrawableScaleKeepsPointGeometry() {
        let size = CGSize(width: 1920, height: 1080)
        func frame(scale: CGFloat) -> TopoFrame {
            TopoFrameIntegrator().frame(
                model: SymairaTopoModel(), size: size, origin: .zero,
                now: Date(timeIntervalSinceReferenceDate: 1000), scheme: .dark,
                displayScale: scale, still: false, paused: false)
        }
        let native = frame(scale: 2)
        let television = frame(scale: 1)
        XCTAssertEqual(native.vectors[0].x, television.vectors[0].x, "surface width in Symaira units")
        XCTAssertEqual(native.vectors[0].y, television.vectors[0].y, "surface height in Symaira units")
        XCTAssertEqual(
            native.vectors[3].w, 2 * television.vectors[3].w,
            "the uniform must track the drawable scale, not the screen scale")
    }
}
