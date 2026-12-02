import SwiftUI
import XCTest

#if os(macOS)
import AppKit
import ApplicationServices

/// Reads the accessibility tree SwiftUI publishes for a view in this process.
///
/// SwiftUI exposes `.accessibilityIdentifier` through the AppKit accessibility tree, not through
/// the NSView hierarchy: a container without its own accessibility element pushes the identifier
/// down onto every control inside and replaces their identifiers (#526). Only the AX tree shows
/// that, so this helper hosts the view in a real window and reads it back through the AX API.
///
/// The AX request must not run on the main thread: the app cannot answer its own query while the
/// main thread is blocked in it. The helper queries from a background queue and pumps the main
/// run loop until the answer arrives. It skips (`nil`) when the process exposes no AX tree at all,
/// which keeps the regression checks meaningful locally without failing where AX is unavailable.
@MainActor
enum AccessibilityTree {
    struct Element: Equatable {
        let role: String
        let identifier: String?
        let description: String?
    }

    /// Windows are retained for the lifetime of the test process, as in `ThemeRenderHost`.
    private static var retainedWindows: [NSWindow] = []
    private static var hasLaunched = false

    /// The AX elements under `view`'s window, or `nil` when the process exposes no AX tree.
    static func elements<V: View>(of view: V, size: CGSize = CGSize(width: 600, height: 400)) -> [Element]? {
        let app = NSApplication.shared
        // `.accessory` keeps the test out of the Dock and the window out of the user's focus.
        app.setActivationPolicy(.accessory)
        if !hasLaunched {
            // Without a finished launch the process registers no window with the window server,
            // and the AX API answers no window list at all.
            app.finishLaunching()
            hasLaunched = true
        }

        let host = NSHostingView(rootView: view)
        host.frame = NSRect(origin: .zero, size: size)
        // The title identifies this window in the process-wide AX tree; other tests and the
        // shared `ThemeRenderHost` keep their own windows alive in the same process.
        let title = "symaira-accessibility-probe-\(UUID().uuidString)"
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled],
            backing: .buffered,
            defer: false
        )
        window.title = title
        window.contentView = host
        window.orderFront(nil)
        window.makeKey()
        host.layoutSubtreeIfNeeded()
        // The window stays retained for the lifetime of the test process, like `ThemeRenderHost`:
        // tearing a hosting view down while its AX elements are still referenced crashes XCTest's
        // memory checker at the end of the test.
        retainedWindows.append(window)

        RunLoop.current.run(until: Date().addingTimeInterval(0.3))

        var result: [Element]?
        let done = DispatchSemaphore(value: 0)
        DispatchQueue.global().async {
            result = readWindow(titled: title)
            done.signal()
        }
        while done.wait(timeout: .now()) == .timedOut {
            RunLoop.current.run(mode: .default, before: Date().addingTimeInterval(0.02))
        }
        // Hide it again without deallocating: the process keeps its AX tree, the user's screen stays clear.
        window.orderOut(nil)
        return result
    }

    private nonisolated static func readWindow(titled title: String) -> [Element]? {
        let application = AXUIElementCreateApplication(getpid())
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(application, kAXWindowsAttribute as CFString, &value) == .success,
            let windows = value as? [AXUIElement],
            let window = windows.first(where: { (attribute($0, kAXTitleAttribute) as? String) == title })
        else { return nil }
        return walk(window)
    }

    private nonisolated static func attribute(_ element: AXUIElement, _ name: String) -> Any? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
        return value
    }

    private nonisolated static func walk(_ element: AXUIElement) -> [Element] {
        let current = Element(
            role: attribute(element, kAXRoleAttribute) as? String ?? "",
            identifier: attribute(element, kAXIdentifierAttribute) as? String,
            description: attribute(element, kAXDescriptionAttribute) as? String)
        let children = (attribute(element, kAXChildrenAttribute) as? [AXUIElement]) ?? []
        return [current] + children.flatMap { walk($0) }
    }
}
#endif
