import SwiftUI
import XCTest

@testable import SymairaTheme

/// Shared components keep their text readable at accessibility text sizes (A11Y-4, #555).
@MainActor
final class AccessibilitySizeLayoutTests: XCTestCase {
    /// Narrowest supported iPhone width.
    private let width: CGFloat = 375
    private let longSubtitle = """
        Finde einen Kurs, lerne in deinem eigenen Tempo weiter und wiederhole, was du noch nicht sicher kannst
        """

    func testSubtitleStaysOneLineAtStandardSizes() throws {
        XCTAssertEqual(
            try pageHeight(subtitle: longSubtitle, .large), try pageHeight(subtitle: "Kurse", .large), accuracy: 0.5)
    }

    func testSubtitleWrapsAtAccessibilitySizes() throws {
        let short = try pageHeight(subtitle: "Kurse", .accessibility5)
        XCTAssertGreaterThan(
            try pageHeight(subtitle: longSubtitle, .accessibility5), short + 1, "The subtitle ends in an ellipsis")
    }

    /// A single long German word fits on one line, so it is not broken in the middle. Only iOS
    /// scales the roles, so elsewhere the word fits either way; CI asserts this on an iOS Simulator.
    func testNoticeGivesTheMessageTheFullWidthAtAccessibilitySizes() throws {
        #if !os(iOS)
        throw XCTSkip("Dynamic Type scaling applies on iOS; other platforms keep the base size")
        #else
        for dismissible in [false, true] {
            let short = try noticeHeight("Ja", dismissible: dismissible)
            XCTAssertEqual(
                try noticeHeight("persönlichen", dismissible: dismissible), short, accuracy: 0.5,
                "The word breaks in the middle (dismissible: \(dismissible))")
        }
        #endif
    }

    private func pageHeight(subtitle: String, _ size: DynamicTypeSize) throws -> CGFloat {
        try height(
            SymairaPage(title: "Katalog", subtitle: subtitle, scrolls: false) { EmptyView() }
                .environment(\.dynamicTypeSize, size))
    }

    private func noticeHeight(_ message: String, dismissible: Bool) throws -> CGFloat {
        try height(
            SymairaNotice(message: message, onDismiss: dismissible ? {} : nil)
                .environment(\.dynamicTypeSize, .accessibility5))
    }

    private func height(_ view: some View) throws -> CGFloat {
        var measured: CGFloat?
        ThemeRenderHost.render(
            view
                .fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { measured = $0 }
                .frame(width: width),
            size: CGSize(width: width, height: 2000))
        return try XCTUnwrap(measured)
    }
}

#if os(macOS)
/// The drawn page capsules answer the pointer (POINTER-1, #553).
@MainActor
final class HoverFeedbackTests: XCTestCase {
    func testHoverShiftsTheFillTowardsTheMiddleAndPressStaysDarker() {
        XCTAssertEqual(symairaHoverBrightness(isHovered: false, isPressed: false, fillIsDark: true), 0)
        XCTAssertGreaterThan(symairaHoverBrightness(isHovered: true, isPressed: false, fillIsDark: true), 0)
        XCTAssertLessThan(symairaHoverBrightness(isHovered: true, isPressed: false, fillIsDark: false), 0)
        XCTAssertEqual(symairaHoverBrightness(isHovered: true, isPressed: true, fillIsDark: true), -0.05)
    }

    func testHoveredFillRendersVisiblyDifferent() throws {
        for (fill, fillIsDark) in [(Color.black, true), (Color(hex: "EEEDEA"), false)] {
            let resting = try brightness(fill, fillIsDark: fillIsDark, hovered: false)
            let hovered = try brightness(fill, fillIsDark: fillIsDark, hovered: true)
            XCTAssertGreaterThan(abs(hovered - resting), 0.03, "hover is invisible on \(fill)")
            XCTAssertEqual(hovered > resting, fillIsDark)
        }
    }

    /// `ImageRenderer` draws SwiftUI's own effects; an offscreen `cacheDisplay` skips `.brightness`.
    private func brightness(_ fill: Color, fillIsDark: Bool, hovered: Bool) throws -> CGFloat {
        let renderer = ImageRenderer(
            content:
                fill
                .frame(width: 40, height: 40)
                .modifier(SymairaHoverFeedback(isPressed: false, fillIsDark: fillIsDark, isEnabled: true))
                .environment(\.symairaIconInteraction, SymairaIconInteraction(hovered: hovered)))
        let image = try XCTUnwrap(renderer.cgImage)
        let bitmap = NSBitmapImageRep(cgImage: image)
        let color = try XCTUnwrap(bitmap.colorAt(x: 20, y: 20)?.usingColorSpace(.sRGB))
        return color.brightnessComponent
    }
}
#endif
