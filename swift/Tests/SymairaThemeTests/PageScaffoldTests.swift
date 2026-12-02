import SwiftUI
import XCTest

@testable import SymairaTheme

@MainActor
final class PageScaffoldTests: XCTestCase {
    func testLoadStatePreservesValuesAndFailures() {
        XCTAssertEqual(SymairaPageLoadState<Int>.idle, .idle)
        XCTAssertNotEqual(SymairaPageLoadState<Int>.idle, .loading)
        XCTAssertEqual(SymairaPageLoadState.loaded([1, 2]), .loaded([1, 2]))
        XCTAssertEqual(SymairaPageLoadState<Int>.failed("Reconnect and retry."), .failed("Reconnect and retry."))
        XCTAssertNotEqual(SymairaPageLoadState<Int>.failed("Offline"), .loaded(0))
    }

    func testAllPlaceholderStatesRenderAtOneFixedHeight() throws {
        for scheme in [ColorScheme.light, .dark] {
            for state in [SymairaPageLoadState<Int>.idle, .loading, .failed("You are offline. Reconnect and retry.")] {
                let view = SymairaPageState(
                    state: state, loading: "Loading requests…", retry: {}, loaded: { _ in Text("Loaded") })
                XCTAssertEqual(
                    try height(view.environment(\.colorScheme, scheme)), SymairaPageLayout.stateHeight, accuracy: 1)
            }
            XCTAssertEqual(
                try height(
                    SymairaPageEmpty(icon: .info, title: "No Requests", message: "Create your first request.")
                        .environment(\.colorScheme, scheme)),
                SymairaPageLayout.stateHeight, accuracy: 1)
            XCTAssertEqual(
                try height(
                    SymairaPageEmpty(icon: .info, title: "No Requests", message: "Create your first request.") {
                        Button("Create Request") {}.symairaButtonStyle(.primary)
                    }.environment(\.colorScheme, scheme)),
                SymairaPageLayout.stateHeight, accuracy: 1)
        }
    }

    func testLoadedContentDoesNotReservePlaceholderHeight() throws {
        let view = SymairaPageState(
            state: .loaded(42), loading: "Loading requests…", retry: {},
            loaded: { value in
                Text("\(value)").frame(height: 80)
            })
        XCTAssertEqual(try height(view), 80, accuracy: 1)
    }

    func testPageAndSheetVariantsRender() {
        ThemeRenderHost.render(SymairaPage(title: "Requests") { Text("Content").symairaCard() })
        ThemeRenderHost.render(
            SymairaPage(title: "Requests", subtitle: "Manage your requests", scrolls: false, maxWidth: 1008) {
                Button("Refresh") {}.symairaButtonStyle(.secondary)
            } content: {
                Text("Self-scrolling table belongs here")
            })
        ThemeRenderHost.render(
            SymairaSheetScaffold(title: "Request Details", dismissTitle: "Close", dismiss: {}) { Text("Details") })
        ThemeRenderHost.render(
            SymairaSheetScaffold(
                title: "Create Request", dismiss: {}, primaryTitle: "Create Request", primaryDisabled: true, primary: {}
            ) {
                Text("Product-owned form")
            })
    }

    func testPageWithoutToolbarReservesNoToolbarRow() throws {
        let content = { Text("Content").frame(height: 80) }
        let withToolbar = try height(
            SymairaPage(title: "Requests", scrolls: false) {
                Button("Refresh") {}
            } content: {
                content()
            })
        let withoutToolbar = try height(SymairaPage(title: "Requests", scrolls: false) { content() })
        XCTAssertEqual(
            withToolbar - withoutToolbar, SymairaPageLayout.toolbarHeight + SymairaSpacing.large, accuracy: 1)
    }

    func testGeometryUsesSharedActionBudget() {
        XCTAssertEqual(SymairaPageLayout.toolbarHeight, 44 * SymairaMetrics.platformScale)
        XCTAssertGreaterThanOrEqual(SymairaPageLayout.toolbarHeight, SymairaMetrics.contentActionHeight)
        XCTAssertEqual(SymairaMetrics.contentActionHorizontalPadding, 20 * SymairaMetrics.platformScale)
    }

    #if os(macOS)
    /// #526: the toolbar identifier stays on one container; each control keeps its own identifier.
    func testPageToolbarKeepsControlIdentifiers() throws {
        guard
            let elements = AccessibilityTree.elements(
                of: SymairaPage(title: "Requests", scrolls: false) {
                    Button("Refresh") {}
                        .symairaButtonStyle(.primary)
                        .accessibilityIdentifier("product.refresh")
                    Menu("More") { Button("Archive") {} }
                        .accessibilityIdentifier("product.more")
                } content: {
                    Text("Content").frame(height: 80)
                })
        else { throw XCTSkip("The test process exposes no accessibility tree.") }

        XCTAssertEqual(elements.filter { $0.identifier == "product.refresh" }.count, 1)
        XCTAssertEqual(elements.filter { $0.identifier == "product.more" }.count, 1)
        let toolbar = elements.filter { $0.identifier == "symaira.page.toolbar" }
        XCTAssertEqual(toolbar.count, 1, "The toolbar identifier must not be copied onto its controls")
        XCTAssertEqual(toolbar.first?.role, "AXGroup")
    }

    /// #526, same container pattern: the state frame identifier must not replace the retry button's.
    func testPageStateRetryKeepsItsIdentifier() throws {
        guard
            let elements = AccessibilityTree.elements(
                of: SymairaPageState<Int, Text>(
                    state: .failed("Offline"), loading: "Loading", retry: {}, loaded: { _ in Text("Loaded") }))
        else { throw XCTSkip("The test process exposes no accessibility tree.") }

        XCTAssertEqual(elements.filter { $0.identifier == "symaira.page.retry" }.count, 1)
        let state = elements.filter { $0.identifier == "symaira.page.state" }
        XCTAssertEqual(state.count, 1, "The state identifier must not be copied onto its actions")
        XCTAssertEqual(state.first?.role, "AXGroup")
    }
    #endif

    /// #532: a long empty-state message grows the block instead of being clipped to the state height.
    func testEmptyStateGrowsWithItsMessageAtPhoneWidth() throws {
        let title = "Keine Lernkarten"
        let message = """
            Noch keine Lernkarten in diesem Fach. Lege eine erste Karte an oder importiere einen Stapel, damit \
            dieses Fach gefüllt wird; die Wiederholungen richten sich danach, wie sicher du die Karten beantwortest. \
            Wähle dazu einen Kurs aus dem Katalog oder erstelle oder importiere einen eigenen in der Werkstatt. \
            Smart lernen wählt dann aus, was du übst, und plant die nächsten Wiederholungen für dich.
            """
        let framed = try height(SymairaPageEmpty(icon: .info, title: title, message: message), width: 393)
        let content = try height(SymairaEmptyState(icon: .info, title: title, message: message), width: 393)
        XCTAssertGreaterThan(
            content, SymairaPageLayout.stateHeight, "The fixture message must need more than the shared state budget")
        XCTAssertEqual(framed, content, accuracy: 1, "The empty state must not clip its message")
    }

    /// #532: loading and error keep the fixed budget, so a state change does not shift the toolbar.
    func testLoadingAndErrorKeepTheFixedStateHeightAtPhoneWidth() throws {
        for state in [SymairaPageLoadState<Int>.idle, .loading, .failed("You are offline. Reconnect and retry.")] {
            let view = SymairaPageState(
                state: state, loading: "Loading requests…", retry: {}, loaded: { _ in Text("Loaded") })
            XCTAssertEqual(try height(view, width: 393), SymairaPageLayout.stateHeight, accuracy: 1)
        }
    }

    private func height(_ view: some View, width: CGFloat = 600) throws -> CGFloat {
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = ProposedViewSize(width: width, height: nil)
        #if os(macOS)
        return try XCTUnwrap(renderer.nsImage).size.height
        #else
        return try XCTUnwrap(renderer.uiImage).size.height
        #endif
    }
}
