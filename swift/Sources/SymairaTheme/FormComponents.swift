import SwiftUI

// MARK: - Text fields

/// Opaque Liquid Topography input surface and appearance-aware focus ring.
///
/// Six of the client apps style their text fields inline today, each with its own
/// padding and border. This is the one place that decision should live.
///
/// The style owns the focus ring. Never add a second `.focused()` to a field that
/// carries `.symaira`: the two focus bindings compete and focus moves fail
/// (GUIDELINES FORM-2, reported by `gui-review.py`). Choose one owner — the
/// native field with plain `.symaira`, the host's focus state with
/// `.symaira(isFocused:)`, or the style itself with `.symaira(focus:)`, which
/// also focuses the field when the chrome is tapped.
public struct SymairaTextFieldStyle: TextFieldStyle {
    private let focusOverride: Bool?
    private let focusBinding: FocusState<Bool>.Binding?

    /// Use the native field's keyboard focus to drive the focus ring.
    public init() {
        focusOverride = nil
        focusBinding = nil
    }

    /// Override the focus ring, for example with the host's `@FocusState`.
    public init(isFocused: Bool) {
        focusOverride = isFocused
        focusBinding = nil
    }

    /// Own the field's focus: the ring follows the binding and a tap on the
    /// chrome sets it, so the field focuses from its whole hit area.
    public init(focus: FocusState<Bool>.Binding) {
        focusOverride = nil
        focusBinding = focus
    }

    /// The chrome. A `focus:` binding also owns `.focused()` and the chrome tap,
    /// so the host applies neither of them itself.
    @ViewBuilder
    public func _body(configuration: TextField<Self._Label>) -> some View {
        let chrome =
            configuration
            .textFieldStyle(.plain)
            .modifier(SymairaTextFieldChrome(focusOverride: focusBinding?.wrappedValue ?? focusOverride))
        if let focusBinding {
            #if os(iOS)
            chrome
                .focused(focusBinding)
                .simultaneousGesture(TapGesture().onEnded { focusBinding.wrappedValue = true })
            #else
            chrome.focused(focusBinding)
            #endif
        } else {
            chrome
        }
    }
}

private struct SymairaTextFieldChrome: ViewModifier {
    @Environment(\.symairaControlTier) private var tier
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var hasKeyboardFocus: Bool

    let focusOverride: Bool?

    nonisolated init(focusOverride: Bool?) {
        self.focusOverride = focusOverride
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: SymairaRadius.control, style: .continuous)
        Group {
            if focusOverride != nil {
                content
            } else {
                content.focused($hasKeyboardFocus)
            }
        }
        .font(SymairaTypography.body)
        .padding(.horizontal, SymairaSpacing.medium)
        // A field lines up with the controls of its tier (CTRL-1): the native `.large` controls in
        // the workbench, the 36 pt page actions in a page toolbar.
        .padding(.vertical, tier == .workbench ? SymairaSpacing.xSmall : SymairaSpacing.small)
        .frame(
            minHeight: tier == .workbench ? SymairaMetrics.workbenchControlHeight : SymairaMetrics.contentActionHeight
        )
        .background(shape.fill(fill))
        .overlay(shape.stroke(border, lineWidth: borderWidth))
        // The whole chrome, not only the inner plain field, is the field's hit
        // area: on iOS a tap on the padding otherwise does not focus the field.
        .contentShape(shape)
        .opacity(isEnabled ? 1 : 0.55)
        #if os(iOS)
        // Simultaneous, so a tap inside the text keeps the field's own editing
        // gestures while a tap on the padding focuses the field (#522).
        .simultaneousGesture(TapGesture().onEnded { focusField() })
        #endif
    }

    /// Focus the field from a tap on the chrome. Only the style's own focus
    /// tracking can be written here; a host-owned ring stays read-only, and the
    /// style's `focus:` binding attaches its own tap for that case.
    private func focusField() {
        guard isEnabled, focusOverride == nil else { return }
        hasKeyboardFocus = true
    }

    private var isFocused: Bool { focusOverride ?? hasKeyboardFocus }

    private var fill: Color {
        SymairaTheme.surfaceRaised(for: colorScheme)
    }

    private var border: Color {
        if isFocused {
            return SymairaTokens.focus
        }
        if contrast == .increased {
            return SymairaTheme.foregroundMuted(for: colorScheme)
        }
        // A control boundary needs 3:1 against its fill and the surface below (COLOR-4).
        return SymairaTheme.controlOutline(for: colorScheme)
    }

    private var borderWidth: CGFloat {
        if isFocused { return 2 }
        return contrast == .increased ? 1.5 : 1
    }
}

extension TextFieldStyle where Self == SymairaTextFieldStyle {
    /// Symaira text field chrome that tracks keyboard focus automatically.
    public static var symaira: SymairaTextFieldStyle { SymairaTextFieldStyle() }

    /// Symaira text field chrome with an explicit focus state.
    public static func symaira(isFocused: Bool) -> SymairaTextFieldStyle {
        SymairaTextFieldStyle(isFocused: isFocused)
    }

    /// Symaira text field chrome that owns the field's focus binding (#522).
    public static func symaira(focus: FocusState<Bool>.Binding) -> SymairaTextFieldStyle {
        SymairaTextFieldStyle(focus: focus)
    }
}

/// An inline text field with Symaira chrome and a contrast-safe prompt.
public struct SymairaTextField: View {
    private let title: String
    @Binding private var text: String
    private let prompt: String

    public init(_ title: String, text: Binding<String>, prompt: String) {
        self.title = title
        self._text = text
        self.prompt = prompt
    }

    public var body: some View {
        TextField(title, text: $text, prompt: Text(prompt).foregroundColor(SymairaTokens.ink3))
            .textFieldStyle(.symaira)
    }
}

// MARK: - Section scaffold

/// A titled group of rows on an opaque shared content card, for page content.
///
/// Use it where a page shows a list of labelled rows as one card (UI catalog E30, variant C):
/// a heading, one `.symairaCard()` holding ``SymairaFormRow``/``SymairaFormDivider`` children
/// and an optional caption footer. The card lives in the page's scroll view, so it must not
/// scroll itself (LAYOUT-5).
///
/// Forms and settings are different: inside a sheet or a Settings window build the native
/// `Form { Section { … } }.formStyle(.grouped)` with native fields (E17, FORM-1). Nested in a
/// page's scroll view a self-scrolling `Form` collapses the rows to zero height.
public struct SymairaCardSection<Content: View>: View {
    private let title: Text?
    private let footer: Text?
    private let content: Content

    /// A section whose heading and footer resolve through the shared string tables.
    public init(
        _ title: LocalizedStringKey? = nil,
        footer: LocalizedStringKey? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title.map { Text($0) }
        self.footer = footer.map { Text($0) }
        self.content = content()
    }

    /// A section with already-resolved strings, shown verbatim (for example localized strings).
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S? = nil,
        footer: S? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title.map { Text($0) }
        self.footer = footer.map { Text($0) }
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: SymairaSpacing.small) {
            if let title {
                title
                    .symairaText(.sectionLabel)
                    .accessibilityAddTraits(.isHeader)
                    .topoProtected()
            }

            VStack(alignment: .leading, spacing: 0) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .symairaCard()
            .topoProtected(hill: true)

            if let footer {
                footer
                    .symairaText(.caption)
                    .fixedSize(horizontal: false, vertical: true)
                    .topoProtected()
            }
        }
    }
}

/// Deprecated alias of ``SymairaCardSection`` for existing call sites.
///
/// Keep using it only where a page section cannot move yet; new code uses
/// ``SymairaCardSection`` on a page and the native grouped `Form` in a sheet or
/// Settings (FORM-1). Five client apps built their own settings scaffold. The
/// differences between them are accidental — heading size, gap above the card,
/// whether a footer is muted — and they are exactly what makes the apps look
/// unrelated.
@available(
    *, deprecated,
    message:
        "In a sheet or Settings use Form { Section { … } }.formStyle(.grouped) with native fields, E17; a titled card of rows on a page uses SymairaCardSection, E30 (UI catalog 2026-11-25)."
)
public struct SymairaFormSection<Content: View>: View {
    private let section: SymairaCardSection<Content>

    public init(
        _ title: String? = nil,
        footer: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.section = SymairaCardSection(title, footer: footer, content: content)
    }

    public var body: some View {
        section
    }
}

private enum FormRowLabelCenter: AlignmentID {
    static func defaultValue(in dimensions: ViewDimensions) -> CGFloat {
        dimensions[VerticalAlignment.center]
    }
}

extension VerticalAlignment {
    fileprivate static let formRowLabelCenter = VerticalAlignment(FormRowLabelCenter.self)
}

/// A single labelled row inside a content card.
///
/// The trailing closure holds the control — a toggle, a picker, a value, a button.
public struct SymairaFormRow<Trailing: View>: View {
    private let label: String
    private let description: String?
    private let trailing: Trailing

    public init(
        _ label: String,
        description: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.label = label
        self.description = description
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .formRowLabelCenter, spacing: SymairaSpacing.large) {
            VStack(alignment: .leading, spacing: SymairaSpacing.xSmall) {
                Text(label)
                    .symairaText(.body)
                    .alignmentGuide(.formRowLabelCenter) { dimensions in
                        // Drop the distance between baselines to isolate the first line's height.
                        let remainingLines = dimensions[.lastTextBaseline] - dimensions[.firstTextBaseline]
                        return (dimensions.height - remainingLines) / 2
                    }
                if let description {
                    Text(description)
                        .symairaText(.caption)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: SymairaSpacing.medium)

            trailing
        }
        .padding(.vertical, SymairaSpacing.small)
        .frame(minHeight: SymairaMetrics.minimumControlHeight)
    }
}

extension SymairaFormRow where Trailing == EmptyView {
    /// A row that carries only a label and description.
    public init(_ label: String, description: String? = nil) {
        self.init(label, description: description) { EmptyView() }
    }
}

/// Hairline between rows of a ``SymairaCardSection``.
public struct SymairaFormDivider: View {
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        Rectangle()
            .fill(SymairaTheme.line(for: colorScheme))
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

// MARK: - Status

/// A small tone-coloured dot with an accessible label.
///
/// Colour alone never carries the meaning: the dot always ships a label for
/// VoiceOver, and callers are expected to place visible text beside it.
public struct SymairaStatusDot: View {
    @Environment(\.colorScheme) private var colorScheme

    private let tone: SymairaTone
    private let accessibilityLabel: String
    private let diameter: CGFloat

    public init(tone: SymairaTone, accessibilityLabel: String, diameter: CGFloat = 8) {
        self.tone = tone
        self.accessibilityLabel = accessibilityLabel
        self.diameter = diameter
    }

    public var body: some View {
        Circle()
            .fill(tone.foreground(for: colorScheme))
            .frame(width: diameter, height: diameter)
            .accessibilityElement()
            .accessibilityLabel(accessibilityLabel)
    }
}

/// A status dot paired with its own text, so the state is never colour-only.
public struct SymairaStatusLabel: View {
    private let tone: SymairaTone
    private let text: String

    public init(_ text: String, tone: SymairaTone) {
        self.tone = tone
        self.text = text
    }

    public var body: some View {
        HStack(spacing: SymairaSpacing.small) {
            SymairaStatusDot(tone: tone, accessibilityLabel: text)
                .accessibilityHidden(true)
            // Primary text next to the dot (UI catalog E22 B); colour never carries the state alone.
            Text(text)
                .symairaText(.body)
        }
        .accessibilityElement(children: .combine)
    }
}
