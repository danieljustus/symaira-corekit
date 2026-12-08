import SwiftUI
import XCTest

@testable import SymairaTheme

/// Content actions wrap instead of truncating at accessibility text sizes (A11Y-4, #544).
@MainActor
final class SymairaContentActionDynamicTypeTests: XCTestCase {
    private let longLabel = "Auf die Merkliste setzen"
    private let shortLabel = "Los"
    private let width: CGFloat = 280

    func testLineLimitIsOneLineOnlyAtStandardSizes() {
        XCTAssertEqual(symairaContentActionLineLimit(.large), 1)
        XCTAssertEqual(symairaContentActionLineLimit(.xxxLarge), 1)
        XCTAssertNil(symairaContentActionLineLimit(.accessibility1))
        XCTAssertNil(symairaContentActionLineLimit(.accessibility5))
    }

    // tvOS draws the system bordered styles, which own their focus effects and metrics, so
    // the Symaira capsule checks below do not apply there.
    #if !os(tvOS)
    func testStandardSizeKeepsOneRowHeight() throws {
        for role in [SymairaButtonRole.primary, .secondary] {
            let short = try height(shortLabel, role, .large)
            XCTAssertEqual(short, SymairaMetrics.contentActionHeight, accuracy: 0.5, "\(role)")
            XCTAssertEqual(try height(longLabel, role, .large), short, accuracy: 0.5, "\(role)")
        }
    }

    func testLongLabelWrapsAtAccessibilitySize() throws {
        try skipWithoutDynamicType()
        for role in [SymairaButtonRole.primary, .secondary] {
            let short = try height(shortLabel, role, .accessibility5)
            let long = try height(longLabel, role, .accessibility5)
            XCTAssertGreaterThan(long, short * 1.5, "\(role) truncates instead of wrapping")
        }
    }

    /// macOS has no Dynamic Type, so the label keeps its size there and fits one line;
    /// the wrap is asserted on iOS (CI runs this suite on an iOS Simulator).
    private func skipWithoutDynamicType() throws {
        #if os(macOS)
        throw XCTSkip("Dynamic Type scaling applies on iOS; macOS keeps the base size")
        #endif
    }

    private func height(
        _ label: String, _ role: SymairaButtonRole, _ size: DynamicTypeSize
    ) throws -> CGFloat {
        var measured: CGFloat?
        ThemeRenderHost.render(
            Button(label) {}
                .symairaButtonStyle(role)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { measured = $0 }
                .frame(width: width)
                .environment(\.dynamicTypeSize, size),
            size: CGSize(width: width, height: 800))
        return try XCTUnwrap(measured)
    }
    #endif
}
