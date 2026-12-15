import SwiftUI

/// Shared page geometry. Loading and error reserve the same content height; the empty
/// state treats it as a minimum so a long message is never clipped.
public enum SymairaPageLayout {
    public static let stateHeight: CGFloat = 240 * SymairaMetrics.platformScale
    public static let toolbarHeight: CGFloat = 44 * SymairaMetrics.platformScale
}

/// Stable header and toolbar, with optional page scrolling. Tables should use `scrolls: false`.
/// Pages without a toolbar (`Toolbar == EmptyView`) reserve no toolbar row.
/// The toolbar is the `page` control tier, the content the `workbench` tier (CTRL-1).
public struct SymairaPage<Toolbar: View, Content: View>: View {
    private let title: String
    private let subtitle: String?
    private let scrolls: Bool
    private let maxWidth: CGFloat
    private let toolbar: Toolbar
    private let content: Content
    private let showsToolbar: Bool
    @ScaledMetric private var toolbarHeight = SymairaPageLayout.toolbarHeight
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(
        title: String, subtitle: String? = nil, scrolls: Bool = true,
        maxWidth: CGFloat = SymairaMetrics.readableContentWidth,
        @ViewBuilder toolbar: () -> Toolbar, @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.scrolls = scrolls
        self.maxWidth = maxWidth
        self.toolbar = toolbar()
        self.content = content()
        self.showsToolbar = Toolbar.self != EmptyView.self
    }

    public var body: some View {
        if scrolls {
            ScrollView { column }
        } else {
            column
        }
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: SymairaSpacing.large) {
            VStack(alignment: .leading, spacing: SymairaSpacing.xSmall) {
                Text(title)
                    .symairaText(.display)
                    .foregroundStyle(SymairaTokens.ink)
                    .topoProtected()
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle ?? " ")
                    .symairaText(.caption)
                    .foregroundStyle(SymairaTokens.ink3)
                    // One line keeps the header stable; at accessibility sizes it wraps instead of
                    // ending in "…" (A11Y-4, #555).
                    .lineLimit(symairaContentActionLineLimit(dynamicTypeSize))
                    .topoProtected()
                    .accessibilityHidden(subtitle == nil)
            }
            if showsToolbar {
                HStack(spacing: SymairaSpacing.medium) { toolbar }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: toolbarHeight)
                    // A container element carries the toolbar identifier; without it SwiftUI pushes the
                    // identifier down and replaces every control's own identifier (product buttons, menus).
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("symaira.page.toolbar")
                    .symairaControlTier(.page)
                    .symairaFocusSection()
            }
            content
                .symairaControlTier(.workbench)
                .symairaFocusSection()
        }
        .padding(SymairaSpacing.xLarge)
        .frame(maxWidth: maxWidth, maxHeight: scrolls ? nil : .infinity, alignment: .topLeading)
        .frame(maxWidth: .infinity, alignment: .top)
    }
}

extension SymairaPage where Toolbar == EmptyView {
    public init(
        title: String, subtitle: String? = nil, scrolls: Bool = true,
        maxWidth: CGFloat = SymairaMetrics.readableContentWidth,
        @ViewBuilder content: () -> Content
    ) {
        self.init(
            title: title, subtitle: subtitle, scrolls: scrolls, maxWidth: maxWidth, toolbar: { EmptyView() },
            content: content)
    }
}

/// Product-owned state; no loading tasks or domain models are retained by the scaffold.
public enum SymairaPageLoadState<Value> {
    case idle
    case loading
    case failed(String)
    case loaded(Value)
}

extension SymairaPageLoadState: Equatable where Value: Equatable {}
extension SymairaPageLoadState: Sendable where Value: Sendable {}

/// Idle/loading and failure reserve one fixed state height. Loaded content decides empty vs populated.
public struct SymairaPageState<Value, Loaded: View>: View {
    private let state: SymairaPageLoadState<Value>
    private let loading: String
    private let retry: () -> Void
    private let loaded: (Value) -> Loaded

    public init(
        state: SymairaPageLoadState<Value>, loading: String, retry: @escaping () -> Void,
        @ViewBuilder loaded: @escaping (Value) -> Loaded
    ) {
        self.state = state
        self.loading = loading
        self.retry = retry
        self.loaded = loaded
    }

    public var body: some View {
        switch state {
        case .idle, .loading:
            SymairaPageStateFrame {
                // Native labelled spinner (UI catalog E24 A).
                ProgressView(loading)
                    .topoProtected()
                    .padding(SymairaSpacing.xLarge)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        case .failed(let message):
            SymairaPageStateFrame {
                VStack(spacing: SymairaSpacing.medium) {
                    SymairaNotice(message: message, tone: .critical)
                    Button(SymairaStrings.retry, action: retry)
                        .symairaButtonStyle(.secondary)
                        .accessibilityIdentifier("symaira.page.retry")
                        .symairaControlTier(.page)
                }
                .padding(SymairaSpacing.medium)
            }
        case .loaded(let value):
            loaded(value)
        }
    }
}

/// Empty result using the loading/error content budget as a minimum, with an optional next action.
/// A message that needs more room grows the block instead of being truncated (STATE-2).
public struct SymairaPageEmpty<Actions: View>: View {
    private let icon: SymairaIcon
    private let title: String
    private let message: String
    private let actions: Actions

    public init(icon: SymairaIcon, title: String, message: String, @ViewBuilder actions: () -> Actions) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actions = actions()
    }

    public var body: some View {
        SymairaPageStateFrame(budget: .minimum) {
            // The next action of an empty page is a page action, not a tool (CTRL-1).
            SymairaEmptyState(icon: icon, title: title, message: message) { actions }
                .symairaControlTier(.page)
        }
    }
}

extension SymairaPageEmpty where Actions == EmptyView {
    public init(icon: SymairaIcon, title: String, message: String) {
        self.init(icon: icon, title: title, message: message) { EmptyView() }
    }
}

/// A single implementation prevents loading, error and empty geometry from drifting.
/// Loading and error keep one fixed budget so a state change never shifts the toolbar;
/// the empty state may grow past it when its message needs the room (STATE-2).
/// Scales with Dynamic Type.
struct SymairaPageStateFrame<Content: View>: View {
    /// `fixed` reserves exactly one state height; `minimum` lets a long empty-state message grow.
    enum Budget {
        case fixed
        case minimum
    }

    @ScaledMetric private var height = SymairaPageLayout.stateHeight
    var budget: Budget = .fixed
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .frame(minHeight: height, maxHeight: budget == .fixed ? height : nil)
            // A container element keeps the state identifier from replacing the retry button's own.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("symaira.page.state")
    }
}

extension View {
    /// tvOS: the remote moves the focus into this area even when nothing in it lies straight
    /// above or below the focused control (a button at the right end of a row under a field).
    @ViewBuilder
    func symairaFocusSection(fillWidth: Bool = true) -> some View {
        #if os(tvOS)
        if fillWidth {
            frame(maxWidth: .infinity, alignment: .leading).focusSection()
        } else {
            focusSection()
        }
        #else
        self
        #endif
    }
}
