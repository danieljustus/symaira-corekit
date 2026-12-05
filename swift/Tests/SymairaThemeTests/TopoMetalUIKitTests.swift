#if canImport(UIKit)
import SwiftUI
import UIKit
import XCTest

@testable import SymairaTheme

/// Runs on iOS/tvOS simulators only (`swift test` on macOS compiles none of it).
@MainActor
final class TopoMetalUIKitTests: XCTestCase {
    private func attached(_ view: TopoMetalView) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        view.frame = window.bounds
        window.addSubview(view)
        window.isHidden = false
        return window
    }

    func testDisplayLinkFollowsPauseAndWindowLifecycle() {
        let model = SymairaTopoModel()
        let view = TopoMetalView()
        let window = attached(view)
        view.configure(model: model, origin: .zero, scheme: .dark, still: false, visible: true)
        if ProcessInfo.processInfo.isLowPowerModeEnabled {
            XCTAssertFalse(view.isDrawing, "Low Power Mode must not run a display link")
        } else {
            XCTAssertTrue(view.isDrawing, "unpaused view in a window runs a display link")
            view.configure(model: model, origin: .zero, scheme: .dark, still: true, visible: true)
            XCTAssertFalse(view.isDrawing, "Reduce Motion / animationEnabled=false stops the link")
            view.configure(model: model, origin: .zero, scheme: .dark, still: false, visible: true)
            XCTAssertTrue(view.isDrawing)
            view.configure(model: model, origin: .zero, scheme: .dark, still: false, visible: false)
            XCTAssertFalse(view.isDrawing, "background scene stops the link")
            view.configure(model: model, origin: .zero, scheme: .dark, still: false, visible: true)
            XCTAssertTrue(view.isDrawing)
            view.removeFromSuperview()
            XCTAssertFalse(view.isDrawing, "removal from the window invalidates the link")
        }
        view.stop()
        withExtendedLifetime(window) {}
    }

    func testDrawableScaleFollowsTheIdiomPolicy() {
        let view = TopoMetalView()
        let window = attached(view)
        view.configure(model: SymairaTopoModel(), origin: .zero, scheme: .dark, still: true, visible: true)
        let screenScale = window.screen.scale > 0 ? window.screen.scale : 1
        let expected = view.traitCollection.userInterfaceIdiom == .tv ? 1 : screenScale
        XCTAssertEqual(
            view.drawableScale, expected,
            "television draws at scale 1; iOS keeps the screen scale")
        view.stop()
        withExtendedLifetime(window) {}
    }

    func testRipplesRaiseTheRateUntilTheyFade() {
        guard !ProcessInfo.processInfo.isLowPowerModeEnabled else { return }
        let model = SymairaTopoModel()
        let view = TopoMetalView()
        let window = attached(view)
        view.configure(model: model, origin: .zero, scheme: .dark, still: false, visible: true)
        XCTAssertTrue(view.isDrawing)
        XCTAssertFalse(view.isFast, "idle drift runs at the 20 fps cap")
        model.ripple(at: CGPoint(x: 100, y: 100))
        view.tick()
        XCTAssertTrue(view.isFast, "a travelling ripple runs at the display maximum")
        model.ripples.removeAll()
        view.tick()
        XCTAssertFalse(view.isFast, "back to the idle cap once the ripples are gone")
        view.stop()
        withExtendedLifetime(window) {}
    }

    func testStopInvalidatesDisplayLinkAndIgnoresLaterConfigure() {
        let model = SymairaTopoModel()
        let view = TopoMetalView()
        let window = attached(view)
        view.configure(model: model, origin: .zero, scheme: .light, still: false, visible: true)
        view.stop()
        XCTAssertFalse(view.isDrawing)
        view.configure(model: model, origin: .zero, scheme: .light, still: false, visible: true)
        XCTAssertFalse(view.isDrawing, "a stopped view never restarts")
        withExtendedLifetime(window) {}
    }

    func testDroppedViewDoesNotLeak() {
        weak var weakView: TopoMetalView?
        autoreleasepool {
            let view = TopoMetalView()
            let window = attached(view)
            view.configure(model: SymairaTopoModel(), origin: .zero, scheme: .dark, still: false, visible: true)
            weakView = view
            view.removeFromSuperview()
            withExtendedLifetime(window) {}
        }
        XCTAssertNil(weakView, "the display link must not retain the view")
    }

    func testStaticFrameDrawsOnDemandOnGeometryChange() throws {
        let model = SymairaTopoModel()
        let view = TopoMetalView()
        let window = attached(view)
        view.configure(model: model, origin: .zero, scheme: .dark, still: true, visible: true)
        view.layoutIfNeeded()
        let drawn = view.framesDrawn
        model.rects["zone"] = (CGRect(x: 0, y: 0, width: 50, height: 50), false)
        RunLoop.main.run(until: Date.now.addingTimeInterval(0.2))
        if drawn == 0 && view.framesDrawn == 0 { throw XCTSkip("No Metal drawable in this environment") }
        XCTAssertGreaterThan(view.framesDrawn, drawn, "protection changes redraw a static surface")
        XCTAssertFalse(view.isDrawing)
        view.stop()
        withExtendedLifetime(window) {}
    }

    #if os(tvOS)
    func testFocusStandsInForThePointer() {
        let model = SymairaTopoModel()
        let view = TopoMetalView()
        let window = attached(view)
        let first = UIButton(frame: CGRect(x: 100, y: 50, width: 60, height: 40))
        let second = UIButton(frame: CGRect(x: 200, y: 100, width: 40, height: 40))
        let outside = UIButton(frame: CGRect(x: 400, y: 0, width: 40, height: 40))
        [first, second, outside].forEach(window.addSubview)
        view.configure(model: model, origin: CGPoint(x: 5, y: 7), scheme: .dark, still: false, visible: true)

        view.focusMoved(to: first)
        XCTAssertEqual(model.pointer, CGPoint(x: 135, y: 77), "focus centre in SymairaTopo.space")
        XCTAssertEqual(model.ripples.count, 1, "a focus move sends a ripple")
        XCTAssertTrue(view.isFast, "the ripple raises the rate at once")
        XCTAssertFalse(model.interactive, "focus never pins the display rate")
        view.focusMoved(to: first)
        XCTAssertEqual(model.ripples.count, 1, "unchanged focus sends no second ripple")
        view.focusMoved(to: second)
        XCTAssertEqual(model.pointer, CGPoint(x: 225, y: 127))
        XCTAssertEqual(model.ripples.count, 1, "rapid moves are throttled like layout ripples")
        view.focusMoved(to: outside)
        XCTAssertNil(model.pointer, "focus off the surface releases the field")

        view.configure(model: model, origin: .zero, scheme: .dark, still: true, visible: true)
        view.focusMoved(to: first)
        XCTAssertNil(model.pointer, "a still surface ignores focus")
        view.stop()
        withExtendedLifetime(window) {}
    }
    #endif
}
#endif
