# Symaira Interface Guidelines

Rules for building and reviewing Symaira app surfaces, so that any agent or
person produces the same intuitive, uncluttered result without re-deriving the
design each time. This file owns structure, behavior, states, copy, keyboard,
accessibility and the review contract. The other three documents stay
authoritative for their part:

| Document | Owns |
| --- | --- |
| [`design/liquid-topography/DESIGN.md`](design/liquid-topography/DESIGN.md) | Normative tokens: colors, type, radii, spacing, topography parameters |
| [`DESIGN.md`](DESIGN.md) | Material hierarchy, platform behavior, accessibility defaults, API migration table |
| [`docs/workspace-foundation.md`](docs/workspace-foundation.md) | Shell API usage and the approved rule inventory with owners |

Where this file is silent, Apple's Human Interface Guidelines apply.

Every rule has an ID for reviews (`STATE-1`), one imperative sentence and the
`SymairaTheme` API that implements it. "Product" means an app repository that
consumes `symaira-corekit` through an exact pin.

## How to use

- **Building:** read this file, then `DESIGN.md`, then
  `docs/workspace-foundation.md`. Write the screen card (section 2) before
  writing code.
- **Reviewing:** run `python3 scripts/gui-review.py <swift-source-root>` for
  the mechanical rules, then walk the manual checklist in section 13. Report
  as `file:line - RULE-ID severity message`.
- **Changing a rule:** change it here together with its implementation and
  regression check, verify it in one real consumer, tag a release. Consumers
  adopt by updating their exact pin. Never patch a product to satisfy a rule
  that its pinned AppKit version does not ship yet.

## 1. Non-negotiables

- **NN-1** Tool before show: a decorative element must serve hierarchy,
  affordance, continuity or feedback; otherwise delete it.
- **NN-2** Roles, never raw values: colors from `SymairaTokens` and
  `SymairaTheme`, type from `SymairaTypography` or `.symairaText(_:)`,
  spacing from `SymairaSpacing`, radii from `SymairaTokens.Radius`.
- **NN-3** Champagne (`primary`) is a brand accent that the shared controls
  already apply; state uses `selected`, `onSelected` and `focus`. Champagne is
  never a text color or a state signal.
- **NN-4** One primary action per screen (`.symairaButtonStyle(.primary)`),
  the only opaque Symaira button; every other action is secondary (native
  Liquid Glass) or a toolbar control. Where the screen's job is destructive, the
  opaque action is `.symairaButtonStyle(.destructive)` instead (ACTION-4).
- **NN-5** Every screen that loads data has loading, empty, error and
  unreachable states; none of them is a blank area or a spinner without words.
- **NN-6** Status is text or icon plus color, never color alone
  (`SymairaTone` through `SymairaStatusLabel`, `SymairaBadge`,
  `SymairaNotice`).
- **NN-7** Readability outranks topography and glass: text and controls are
  `.topoProtected()`, reading surfaces are opaque (`.symairaCard()`), glass is
  for chrome and controls (secondary and toolbar buttons), never behind
  reading text.
- **NN-8** Destructive or consequential actions are confirmed with the verb in
  the button, or they are undoable; never immediate, never "OK".
- **NN-9** Everything reachable by pointer is reachable by keyboard and named
  for VoiceOver.
- **NN-10** Product logic, destinations, domain models and preference keys stay
  in the product; a reusable design or interaction rule moves here first.

## 2. Screen card (write before coding)

Six lines, kept in the pull request or issue:

1. **Destination:** where the screen sits in the sidebar (3 to 7 top-level
   destinations per app).
2. **Job:** the one thing the user comes here to do, which is the primary
   action.
3. **Data:** what loads, from where (CLI, MCP, HTTP), how stale it may be.
4. **States:** loading text, empty title plus message plus next action, error
   retry, unreachable backend.
5. **Density:** prose column (`SymairaMetrics.readableContentWidth`),
   dashboard grid, or table.
6. **Platform:** macOS workspace, iOS, or both; preference keys touched.

## 3. Shell and navigation (macOS)

- **SHELL-1** Use `SymairaWorkspace(sidebar:topography:navigation:content:)`
  with `SymairaSidebarState`; do not build a second shell, split view or
  sidebar.
- **SHELL-2** Apply `.symairaWorkspaceWindow()` to the `WindowGroup` and mount
  `SymairaWorkspaceToolbar(sidebar:openSettings:)`; the gear opens the native
  `Settings { }` scene directly, without a menu in between.
- **SHELL-3** Sidebar destinations use
  `SymairaNavigationButton(_:icon:isSelected:showsLabel:action:)` with a
  `SymairaIcon` and a clear noun label. Settings is never a destination.
- **SHELL-4** Minimum window width is the default sidebar plus
  `SymairaSidebarState.contentReserve` (272 + 568 = 840 pt). Products set
  `.frame(minWidth:minHeight:)` at or above 840 × 560 and a `.defaultSize`.
- **SHELL-5** Windows are freely resizable, restore their frame, and keep
  mounted content, drafts and scroll position across sidebar toggles.
- **SHELL-6** The sidebar holds navigation and one compact status line
  (`SymairaStatusLabel`, or `SymairaStatusDot` in the icon rail); no forms and
  no actions in it.
- **SHELL-7** Settings live in `SymairaSettingsScene { }` (native `Settings`,
  ⌘,), opened directly by `SymairaSettingsButton()` on macOS, and contain
  `SymairaAppearancePicker(selection:)` bound to the product's existing
  preference key; appearance changes apply to every open window.
- **SHELL-8** Pass `topography:` only for the main overview; omit it behind
  dense lists, tables and settings.
- **SHELL-9** Provide `.commands { SymairaCommands(destinations:selection:) }`
  using the same ordered destinations and product-owned selection as the sidebar
  for ⌘1 to ⌘9; add native commands for primary actions and ⌘R refresh alongside
  it. `SymairaSidebarState` continues to own layout, not navigation selection.

## 4. Screen layout

- **LAYOUT-1** Use `SymairaPage` for a stable title in
  `.symairaText(.display)` and a one-line subtitle, both `.topoProtected()`.
  The subtitle may be omitted; its line remains reserved to align controls.
- **LAYOUT-2** Running text (paragraphs, notices, empty-state and onboarding
  copy) stays within `SymairaMetrics.proseMeasure` (440 pt, about 71 to 73
  characters of body text; the literature asks for 45 to 75).
  `SymairaMetrics.readableContentWidth` (760 pt) is the page column for cards,
  forms and lists, not a measure for text; dashboards and tables may use a wider
  product-owned budget.
- **LAYOUT-3** Content that carries text sits on `.symairaCard()`; sections
  inside a card are separated by `SymairaFormDivider()` and a
  `.sectionLabel`, not by a second card.
- **LAYOUT-4** Lists with more than roughly eight homogeneous rows become a
  native `Table` with sortable columns; shorter or heterogeneous lists are
  cards or rows.
- **LAYOUT-5** No nested scroll views: either the page scrolls or the table
  scrolls, never both.
- **LAYOUT-6** Spacing comes from `SymairaSpacing` (4 pt grid): page padding
  `xLarge`, gaps between cards `medium`, inside cards `small`.
- **LAYOUT-7** A toolbar row inside a page has a fixed height, so switching
  pages does not shift the content below it.
- **LAYOUT-8** Dashboards order summary values first (bounded values as
  `Gauge(value:)` with a `currentValueLabel`, other figures as
  `LabeledContent`), then charts, then tables, then event logs; at most five
  summary values in one row.

## 5. States and feedback

- **STATE-1** Loading: `ProgressView("Loading campaigns…")` with a specific
  noun and the ellipsis character; never a bare `ProgressView()`.
- **STATE-2** Empty: `SymairaEmptyState(icon:title:message:actions:)` with a
  title that names what is missing, a message that says how it gets filled,
  and at most one action that does exactly that. The message always wraps
  fully: `SymairaPageEmpty` grows past the shared state height instead of
  truncating it. A nested empty section may use one muted caption line instead.
- **STATE-3** Error: `SymairaNotice(message:tone:onDismiss:)` with
  `.critical`, or the empty-state layout with a Retry action; the message names
  the cause and the next step.
- **STATE-4** Unreachable backend: a persistent `SymairaStatusLabel` in the
  sidebar plus the error state where content would start; never silent zeros.
- **STATE-5** Success: an inline `SymairaNotice` with `.positive` or a status
  change; no modal alert for success. Page loading/error/empty placeholders use
  `SymairaPageState` and `SymairaPageEmpty` with one shared fixed state height,
  so state changes do not shift the page toolbar.
- **STATE-6** A disabled control carries `SymairaLockedLabel` or a caption
  that says why; opacity alone is not a signal.
- **STATE-7** Progress with a known duration is a native
  `ProgressView(value:)`; unknown duration is a labelled `ProgressView("…")`;
  both keep the layout size stable. Product-drawn meters keep the quiet groove
  (`SymairaBarColors.track` with `trackOutline`, `ink` fill).
- **STATE-8** Counts and summaries render only from loaded data; after a
  failed load the error appears where content would start, not zero values.
- **STATE-9** Topography follows the app state through `SymairaTopoModel`:
  `.thinking` while working, `.problem` on failure, `.input` when a field
  needs the user, `.idle` otherwise. The information still lives in text.

## 6. Actions, dialogs and destructive operations

- **CTRL-1** Every control belongs to one of three tiers (revised 2026-11-26 in
  the Soundworks pilot, after Apple's split of a navigation layer above the
  content). Within a tier controls look alike and share one height; between
  tiers they differ in material, size and motion, so the eye can tell where it
  navigates, acts on the page, or works on content.

  | Tier | Where | Controls |
  | --- | --- | --- |
  | Navigation | Sidebar, window toolbar (the workspace shell) | `SymairaNavigationButton` with animated Symaira icons, glass toolbar buttons |
  | Page | `SymairaPage` toolbar, sheet footer, empty-state and error actions | One 36 pt capsule height: primary (opaque `ink`), destructive (opaque `critical`), secondary (glass), Symaira text fields, extra-large segments, menus and glass icon buttons |
  | Workbench | `SymairaPage` content: inspectors, panels, lists, cards, form rows | Native solid controls in `.large` (28 pt, `SymairaMetrics.workbenchControlHeight`): `borderedProminent` primary in `ink` and destructive in `critical`, `bordered` secondary and icon buttons, 28 pt text fields; no glass |

  `SymairaPage` sets `.symairaControlTier(.page)` on its toolbar and
  `.symairaControlTier(.workbench)` on its content; `SymairaPageEmpty` and the
  retry action of `SymairaPageState` are page actions again. A sheet sets
  `.symairaControlTier(.page)` on its `NavigationStack` and `.workbench` on its
  `Form`; a Settings window sets `.workbench` on its `Form`. `symairaButtonStyle`,
  `SymairaSegmentedControl` and `SymairaTextFieldStyle` follow the tier; native
  controls follow the control size the tier sets. A row of tools under the page
  toolbar (filters, zoom, loop) belongs to the content, not the toolbar.
- **ACTION-1** Button labels are specific verbs ("Execute Campaign",
  "Save API Key"); never "OK", "Continue", "Yes", "Submit".
- **ACTION-2** Primary and secondary actions share geometry through
  `.symairaButtonStyle(.primary/.secondary)`. In the page tier
  (`SymairaMetrics.contentActionHeight`, 20 pt horizontal padding) primary is
  the opaque Symaira button and secondary native interactive Liquid Glass on
  macOS/iOS 26+ (opaque `raised` under Reduce Transparency and on older
  systems); in the workbench tier both are the native solid buttons (CTRL-1). Switching role or label must not change size; reserve width for
  stateful labels, and give a secondary label in a crowded row `.fixedSize()`
  so it is not truncated to "…".
- **ACTION-3** Confirm consequential or irreversible actions with
  `confirmationDialog` or `.alert`: the primary button repeats the verb, the
  message states the consequence in one sentence, `Cancel` has
  `role: .cancel`.
- **ACTION-4** Prefer undo (`UndoManager`, ⌘Z) over confirmation for local,
  reversible deletes; mark the control with `role: .destructive`. A visible
  destructive button is `Button(role: .destructive)` with
  `.symairaButtonStyle(.destructive)` (UI catalog E03, prominent red, revised
  2026-11-27): opaque `critical` with an `on-critical` label in the primary's
  geometry, 4.5:1 or more in both appearances. Never `.tint(.red)`: the system
  red puts white labels below 4.5:1 (COLOR-1). Use it for the confirming step or
  the one destructive page action; row-level deletes stay in the context menu.
- **ACTION-5** Sheets are native: `.sheet { NavigationStack { Form { … } } }`
  with `ToolbarItem(placement: .cancellationAction)` and
  `.confirmationAction`; the system maps Esc and Return. A toolbar button
  carries `.symairaToolbarItem()`: the bar draws the capsule (one per item,
  iOS 26 Liquid Glass) or a bare bar button on older systems, so the button
  itself adds no surface — without the marker `.secondary` and `.primary`
  paint a second capsule inside the system one (#530). The cancel button
  carries `.symairaButtonStyle(.secondary)`, the confirming verb
  `.symairaButtonStyle(.primary)`; in the bar both read as ink-toned labels,
  while a footer keeps the glass secondary and the opaque primary. The footer
  is the page tier, the form the workbench tier (CTRL-1).
- **ACTION-6** Sheets are for multi-step or multi-field work; a single toggle
  or small choice is inline or a popover.
- **ACTION-7** Long-running actions disable their trigger, show progress where
  the result will appear, and stay cancelable.
- **ACTION-8** No modal alert for information; use `SymairaNotice`.
- **ACTION-9** Table rows and cards expose their actions in a `.contextMenu`
  as well as inline.

## 7. Forms and settings

- **FORM-1** Build forms and settings from the native
  `Form { Section { … } }.formStyle(.grouped)` with `LabeledContent`, `Toggle`,
  `Picker` and native fields. `SymairaFormRow` and `SymairaFormDivider` remain
  for list rows inside a `.symairaCard()` (UI catalog E30), not for forms; a
  titled group of such rows on a page is `SymairaCardSection(title:footer:)`.
  Never nest a `Form` in a page's scroll view: it scrolls itself and the rows
  collapse to zero height (LAYOUT-5).
- **FORM-2** Inside a `Form`, fields are native. Outside a form (search bar,
  inline field on a card) a field uses `.textFieldStyle(.symaira)`, which
  shows a 2 pt focus ring automatically. The label names the field; the
  placeholder shows an example or the default ("Auto-detect", "Default
  (~/Library/…)"). Use `SymairaTextField(_:text:prompt:)` for an `ink3`
  placeholder, or pass `prompt: Text(…).foregroundColor(SymairaTokens.ink3)`
  to a native field that needs a different initializer. The style owns the focus
  ring: a field that needs SwiftUI focus control uses
  `.symaira(isFocused: focus == .field)` or `.symaira(focus: $isFocused)` and
  never a second `.focused()` on the same field, whose two bindings compete and
  fail focus moves (`gui-review.py` FORM-2). The chrome is the field's whole hit
  area, so a tap on its padding focuses the field on iOS with plain `.symaira`
  and with `.symaira(focus:)`; `.symaira(isFocused:)` stays read-only, there the
  consumer keeps its own tap.
- **FORM-3** Validate inline below the field (`.caption` in `critical`) and
  move focus to the first error on submit; never block paste.
- **FORM-4** Secrets use `SecureField`, are stored through `SymairaKeychain`,
  and never appear in error text or logs.
- **FORM-5** Two to four options are a `SymairaSegmentedControl` (UI catalog
  E07, revised 2026-11-26): the native `Picker(.segmented)` with
  `.tint(SymairaTokens.selected)` and its natural width, so no label is
  truncated. It is 36 pt (`SymairaMetrics.segmentedControlHeight`) in the page
  tier and takes the 28 pt of the workbench tier there (CTRL-1). The system draws the glass rail and handles
  press, drag, keyboard and VoiceOver; the clear lens of iOS and Catalyst apps
  does not exist in the macOS control and is not imitated. Inside
  a `Form` it sits in `LabeledContent`; longer lists and filters are a
  `Picker(.menu)` whose first option is the unfiltered default; on/off is
  `Toggle(.switch)` with `.tint(SymairaTokens.selected)`; numbers use
  `Stepper`, dates a compact `DatePicker`, sliders `.tint(SymairaTokens.ink)`.
- **FORM-6** Settings persist under the product's existing keys; previews and
  tests write nothing.
- **FORM-7** Group settings by task (Connection, Configuration, Appearance,
  About); a section footer explains consequences where they exist.
- **FORM-8** Onboarding uses `SymairaOnboardingScaffold` with
  `SymairaOnboardingFlow`; steps are skippable unless they gate the product.
- **FORM-9** The `SymairaPage` toolbar is the page tier and gets
  `.controlSize(.extraLarge)` from `SymairaPage` itself (CTRL-1): on macOS 26
  its native segments, menus, switches and glass icon buttons become 36 pt
  capsules, as high as the page actions. A tools row under it is workbench. Adjacent icon buttons sit in
  `SymairaGlassEffectContainer(spacing: 0)` so they stay separate circles.
  Never wrap these controls in `ViewThatFits`: the extra-large sizes made
  AppKit's layout oscillate until it crashed; only an optional display
  element (a meter) may give way.
- **FORM-10** In a grouped `Form` on macOS, a control taller than one text line
  (`SymairaSegmentedControl`, a `.symairaButtonStyle` action) inside
  `LabeledContent` carries `.symairaFormRowControl()`: the row aligns label and
  control at the top and ignores alignment guides, so the control would hang
  below the row title. The modifier changes nothing on other platforms, where a
  row stacks a wide control under its label (#524).
- **NATIVE-1** Apple platforms use the native control wherever the UI catalog
  (`design/ui-catalog/ui-catalog.md`, decided 2026-11-25) chose it: search
  `.searchable`, tabs `TabView` (iOS), tables `Table`, details
  `DisclosureGroup`, confirmation `.alert`, sheets as in ACTION-5. Deprecated
  Symaira controls (`SymairaFormSection`, `SymairaFilterMenu`, `.symairaSwitch`, `SymairaIconButton`,
  `SymairaProgressStyle`, `SymairaLoadingState`, `SymairaSheetScaffold`,
  `SymairaStatTile`) are flagged by `gui-review.py`.

## 8. Color, typography and icons

- **COLOR-1** Use adaptive roles (`SymairaTokens.ink`, `ink2`, `ink3`,
  `surface`, `raised`, `line`, `controlOutline`, `positive`, `warning`,
  `critical`); no `Color(hex:)`, no `.red`, `.green`, `.orange`, no
  `Color.white` or `Color.black` on surfaces.
- **COLOR-2** `selected`, `onSelected` and `focus` carry state; `primary` is
  reserved for the brand accents the shared controls already apply. Glass
  buttons stay neutral: `.symairaButtonStyle(.toolbar)` and `.secondary` ignore
  a window-wide `.tint(SymairaTokens.selected)`, which colors selected
  segments and switches only.
- **COLOR-3** Status colors always pair with `SymairaTone` text or icon. Live
  measured values are `ink`; sample data gets a neutral icon and the word
  "Example". There is no informational hue: a message without a status is
  `.neutral` (`ink-2` plus the info icon), the default of `SymairaNotice`;
  `.informative` remains only as a neutral alias.
- **COLOR-4** Opaque controls (Symaira text fields, the secondary button
  without glass) carry a 1 pt `controlOutline` (`SymairaTheme.controlOutline(for:)`,
  at least 3:1 against `raised`, `surface` and `canvas`) in both appearances;
  never rely on fill alone. `line` stays the quiet stroke of cards, dividers and
  tables. Native glass draws its own edge; its opaque fallback keeps the outline.
- **TYPE-1** Fonts come from `SymairaTypography` roles or `.symairaText(_:)`
  (Google Sans Flex `opsz` 18 only for the wordmark, display and screen titles;
  Figtree for every other text: headings, metrics, running text, labels and
  captions); no `.font(.system(size:))` and no
  `.font(.headline)` or other system text styles. Running text users read at
  length (lessons, articles, reading panes) is `.symairaText(.reading)`:
  Figtree 16 / 450 on the `body` line height, its inline labels
  `.readingEmphasized` (600), both following the `body` Dynamic Type curve;
  UI text stays `body`/`bodyEmphasized`.
- **TYPE-2** Numbers that update use tabular digits (`SymairaTypography.stat`,
  `.readout`, or `.monospacedDigit()`); numeric table columns align trailing.
- **TYPE-3** Weights: Figtree body, reading and captions 450, labels and buttons 550,
  emphasis and section labels 600, sub-headings 650, headings and metrics 700;
  Google Sans Flex display and titles 700; no other weights.
- **TYPE-4** Small gray text (secondary text, captions) goes through
  `.symairaText(.secondary)` or `.symairaText(.caption)`, not `.font(...)` plus
  a muted foreground: the role opens tracking by +0.01em in dark appearance.
  Never disable text antialiasing.
- **TYPE-5** Wrapped text keeps the line height of its role (DESIGN.md
  `lineHeight`: body and reading 1.5, caption 1.4), which `.font(role)` and `.symairaText(_:)`
  apply themselves; single lines and controls keep their height. Do not add
  `.lineSpacing` to role-styled text.
- **ICON-1** Icons are `SymairaIcon` cases through `SymairaIconView`,
  `Label(_:symairaIcon:)` and the `icon:` initializers of the shared
  components. An SF Symbol string is acceptable only where no case
  exists, and then the case is added to `Brand/Icons/icons.svg` instead of
  staying in the product.
  Shared cases include `operate`, `restart`, `memory`, `battery`, `keepAwake`,
  `expired` and `externalDrive`.
- **ICON-2** Icon-only controls carry `.accessibilityLabel` and `.help(...)`.
  An icon button is `Button { } label: { Label { Text(title) } icon:
  { Image(symairaIcon: icon, size: 16) }.labelStyle(.iconOnly) }` with
  `.symairaButtonStyle(.toolbar)` and `.buttonBorderShape(.circle)` (Liquid
  Glass, UI catalog E04). Do not use `Label(_:symairaIcon:)` there: the glass
  button style renders its `SymairaIconView` as an empty circle (#510, same
  limitation as ICON-4 and IOS-6).
- **ICON-3** Toolbar controls use `.symairaButtonStyle(.toolbar)` (glass);
  content actions never do.
- **ICON-4** Use `Image(symairaIcon:)` rather than `SymairaIconView` in a
  `Menu` label; borderless macOS menus can render the latter blank.

## 9. Motion, materials and topography

- **MOTION-1** Topography sits behind the main overview only, passed as
  `topography:` to `SymairaWorkspace` (macOS) or `.symairaTopography(_:)`
  (iOS and tvOS, IOS-5, TV-1); never behind settings, tables or dense lists,
  and never mounted directly in a product.
- **MOTION-2** Every text-bearing element in a topography area is
  `.topoProtected()`; cards protect their whole surface (`hill: true`);
  headers protect each text, not the whole stack.
- **MOTION-3** Glass (`SymairaGlassEffectContainer`, `.symairaGlassChrome`,
  secondary and toolbar buttons) is for navigation chrome and controls;
  reading surfaces stay `surface` or `raised`.
- **MOTION-4** No gradients on surfaces, no textures or images as backgrounds,
  no shadows except on floating elements (menus, popovers, composer).
- **MOTION-5** Keep product motion interruptible and tied to state transitions;
  the shared components honor Reduce Motion, Reduce Transparency and Low Power.
  Milestone feedback may play once per recorded state change (e.g. a saved goal
  completion), for at most about 2 seconds. Text carries the meaning and stays
  readable without motion. Suppress particles under Reduce Motion; stop drawing
  and remove the effect or its timeline when it finishes or is dismissed, rather
  than leaving it animating out of sight. Use `SymairaTheme.springPress` (0.25 s,
  0.45 bounce) for press feedback, `springPop` (0.5 s, 0.5 bounce) for reveals and
  `springFill` (0.9 s, 0.15 bounce) for progress fills. Read
  `@Environment(\.accessibilityReduceMotion)` and pass `nil` instead of the spring
  when Reduce Motion is on. Keep confetti and particle bursts product-local
  until a second real consumer needs the same effect.
- **MOTION-6** `SymairaBackdrop`, `BlueprintGrid`, `AmbientGlows`,
  `.glassCard()`, `.glassmorphicPanel()` and the fixed `Color.symaira*`
  aliases are compatibility APIs; add no new call sites.

## 10. Keyboard, pointer and accessibility

- **KEY-1** Every primary action and destination has a ⌘ shortcut through menu
  commands (`SymairaCommands(destinations:selection:)` covers the first nine
  destinations); Esc cancels, Return confirms, Delete removes the selection in
  lists.
- **KEY-2** Tab order follows reading order; custom controls are
  `.focusable()` and show the 2 pt `focus` ring.
- **POINTER-1** Interactive rows and cards have a hover state; the shared
  styles provide it, a `.plain` button wrapper must add its own. The drawn
  `primary`, `destructive` and opaque `secondary` capsules shift their fill
  while the pointer is over them; native glass draws its own response. Buttons
  keep the system arrow pointer, as native macOS buttons do: the pointing hand
  (`.pointerStyle(.link)`) belongs to links, so products do not add it to
  controls.
- **POINTER-2** Rows, cards and table cells have a `.contextMenu` with their
  relevant actions.
- **POINTER-3** Icon-only and truncated controls have `.help` tooltips.
- **A11Y-1** Every control has a meaningful `accessibilityLabel`; decorative
  images are `.accessibilityHidden(true)`.
- **A11Y-2** Status changes are announced through text (`SymairaStatusLabel`,
  `SymairaNotice`), not through color or motion.
- **A11Y-3** Touch targets are at least 44 pt on iOS. On macOS page actions are
  36 pt and workbench controls 28 pt (`SymairaMetrics.contentActionHeight`,
  `.workbenchControlHeight`, CTRL-1); no clickable control is smaller than the
  native `.large` size except the small inline controls Apple draws itself.
- **A11Y-4** Dynamic Type scales every role on iOS; never fix a frame height
  that clips at accessibility sizes. `SymairaIconView` scales its `size`
  relative to `.body`, so icons grow with the text next to them.
- **A11Y-5** Increase Contrast strengthens outlines and Reduce Transparency
  replaces glass with opaque `sidebar`; both come from the shared components
  and must not be overridden.

## 11. Copy

- **COPY-1** Ship English (source) and German, follow the system language
  automatically, and do not add an in-app language switch. Route user-facing
  strings through one product-owned lookup helper (`L("English source text")`)
  that resolves the compiled `Localizable.xcstrings` using the product's
  resource bundle (`Bundle.module` for SwiftPM resources), not the shared kit. Run
  `python3 swift/scripts/check-strings.py <source-root> <catalog>` from the
  pinned CoreKit checkout in product CI, once per source root and catalog, to
  fail on missing German translations. Use literal English keys with format
  arguments instead of interpolating values into lookup keys.
  Set `defaultLocalization: "en"` in the product's `Package.swift` and list
  `en` and `de` in the app's `Info.plist` `CFBundleLocalizations` array for
  system menus. For macOS apps that export `NSServices`, provide localized
  `ServicesMenu.strings` in the app bundle for service menu titles.
- **COPY-2** Title Case for window titles, destinations, section titles,
  buttons and menu items; sentence case for messages, captions and footers.
- **COPY-3** Ongoing work ends with the ellipsis character "…" ("Loading…",
  "Saving…"); never three dots.
- **COPY-4** Numerals for counts ("8 requests"); tabular digits where they
  update.
- **COPY-5** Error text says what happened and what to do next, in the second
  person, without stack traces or secrets.
- **COPY-6** Empty-state copy names the missing thing and the way to create
  it; no humor, no exclamation marks.
- **COPY-7** Product names are singular and spelled as in the brand assets
  (Symaira EraseMe, Symaira Cockpit); "SymSkills" is the only plural.

## 12. iOS

- **IOS-1** Use native `NavigationSplitView` and `TabView`; the drag-resizable
  desktop workspace is macOS only.
- **IOS-2** Shared colors, type roles, actions, meters, the appearance picker
  and `.topoProtected()` apply; `.preferredColorScheme(selection.colorScheme)`
  applies the appearance.
- **IOS-3** Primary actions sit at the bottom within thumb reach; destructive
  actions use confirmation sheets.
- **IOS-4** Low Power Mode pauses the topography; never force animation.
- **IOS-5** The main overview mounts the topography with
  `.symairaTopography(model)` inside its navigation stack, the iOS counterpart
  of `SymairaWorkspace(topography:)`; dense lists, tables and settings pass
  `nil` or omit it (MOTION-1).
- **IOS-6** Tab bar and toolbar items use
  `Label { Text(title) } icon: { Image(symairaIcon:) }`; both bars render only
  `Image`, so `Label(_:symairaIcon:)` shows no icon there (a toolbar shows the
  title instead).
- **IOS-7** Type roles keep the shared scale on iOS (`SymairaMetrics.textScale`
  is 1), so body text is 13.5 pt at the default Dynamic Type size and Dynamic
  Type scales every role from there. Apple's 17 pt and the 15 pt of v0.28.1 read
  as oversized in dense Symaira screens (#523, #525). Spacing, radii and icon
  sizes keep the shared scale too; never size iOS text by hand to compensate.

tvOS follows the iOS rules unless a TV rule says otherwise:

- **TV-1** The home screen mounts the topography with
  `.symairaTopography(model)` behind its shelves, as IOS-5 does; the
  full-screen player, artwork-filled detail pages, lists and settings pass
  `nil` (MOTION-1). Posters and cards over the field are
  `.topoProtected(hill: true)`, shelf titles `.topoProtected()` (MOTION-2).
- **TV-2** Focus stands in for the pointer: the field bends around the focused
  item and every focus move sends a ripple from it. The product adds nothing
  for this; focus feedback itself stays with the native controls (card or lift
  style), the topography never replaces it.
- **TV-3** The topography follows `SymairaMetrics.platformScale` like every
  other size (terrain, line width, ripples, protection margins); never rescale
  or retune its tokens in a product.

## 13. Review contract

Report per file, VS Code clickable, terse:

```text
## Sources/App/Views/RequestsView.swift
Sources/App/Views/RequestsView.swift:152 - STATE-1 warn bare ProgressView(); use ProgressView("Loading events…")

## project
project - POINTER-2 info no context menus on rows or cards
```

Severity: `error` violates a non-negotiable or the token contract; `warn`
violates a rule that has an existing shared replacement; `info` marks a
judgment call or a project-level absence.

**Mechanical** (`scripts/gui-review.py`): COLOR-1, TYPE-1, ICON-1, ICON-2, ICON-4, FORM-2,
FORM-5, STATE-1, ACTION-1, COPY-3, MOTION-1, MOTION-4, MOTION-6, NATIVE-1, SHELL-1, and
project-level absences KEY-1, SHELL-7, SHELL-9, POINTER-2, POINTER-3. REVIEW-1
reports an unusable `gui-review: allow` marker.
Run `scripts/check-strings.py` separately for COPY-1 catalog coverage.

**Allow marker.** A finding that is correct for the screen and cannot follow the
rule — board squares whose colors are fixed, a glyph sized to its square — is
marked in the source; it is never silenced by editing the report. The marker sits
on the finding's line or the line above, names one or more comma-separated rule
ids and gives a reason:

```swift
// gui-review: allow COLOR-1,TYPE-1 board squares and glyphs are fixed by the game
let square = Color(hex: 0xEBECD0)
```

A marker without a reason, without a rule id, or with a rule id this tool does
not report suppresses nothing and is itself a REVIEW-1 warn finding. Allowed
findings are reported as `info` under `## allowed` in the text report (and carry
`"allowed": true` plus `"reason"` in `--format json`), so they stay visible and
do not fail `--fail-on error`. Project-level absences cannot be allowed.

**Manual checklist** (one pass per screen):

1. Section 2 screen card exists and matches the implementation.
2. NN-4: exactly one primary action.
3. STATE-1 to STATE-8: loading, empty, error and unreachable are all present
   and look like the shared components.
4. STATE-2: the empty state offers its one action when one exists.
5. ACTION-3 and ACTION-4: destructive paths are confirmed with the verb or are
   undoable.
6. ACTION-5: sheets use the scaffold with Esc and Return.
7. LAYOUT-1 and LAYOUT-5: stable header, no nested scrolling.
8. FORM-6: preference keys unchanged.
9. MOTION-1 and MOTION-2: topography placement and protection.
10. TYPE-2: numeric columns use tabular digits and trailing alignment.
11. A11Y-1: labels on every control.
12. Both appearances and Reduce Motion checked in a running build; say what
    was not run.
13. A11Y-4 and A11Y-5: the rendered accessibility check below, once per
    stateful tile, row or card.

**Rendered accessibility check.** A clean `gui-review.py` report covers only
the mechanical rules; it never implies runtime compliance with A11Y-4 or
A11Y-5. A full `accessibilityLabel` does not prove the caption beside it is
visible either. In a running build, at the largest accessibility size the
platform offers and at the narrowest supported width, record one line per
screen element:

```text
RequestsView row (iOS 26 sim, iPhone SE width, AX5, dark, de):
  visible: "Fortsetzen · 1:42:05 verbleibend" - passed (wraps to 2 lines, no overlap with progress or actions)
  state change: paused -> playing - passed
  VoiceOver name/value/action - passed; Reduce Transparency - passed; Increase Contrast - passed
  keyboard (Mac) - not applicable; TV focus - not run (no tvOS target in this build)
Continue tile (iOS 26 sim, iPhone SE width, AX3, light, en):
  visible: "1:42:05 left" - failed (clipped to "1:4…" by a fixed tile height; VoiceOver still reads the full value)
```

- Record platform, actual size category, width, appearance and language. Use
  the longest localized string and at least one state change.
- Name the text that must stay visible and state whether text, progress and
  actions overlap or clip. A timestamp truncated to "1:4…" or hidden behind a
  progress bar is `failed`, even when VoiceOver reads the full value.
- Check VoiceOver name, value and action, Reduce Transparency and Increase
  Contrast where the platform supports them, plus the target's own input:
  keyboard access on macOS, focus on tvOS.
- Each check is `passed`, `failed`, `not run` or `not applicable`; never leave
  one out. Evidence is sanitized: fixture data only, no personal libraries,
  accounts or paths.

## 14. Anti-patterns (flag on sight)

- A second theme, token file, icon set or shell inside a product.
- `NavigationSplitView` as the macOS shell, hamburger menus, bottom tab bars on
  macOS, floating action buttons.
- A spinner without words; an empty list rendering as blank; zero counts after
  a failed load.
- "Are you sure?" with OK/Cancel; a destructive action without confirmation
  or undo.
- Champagne text, champagne as a state, gradients, glass behind text, shadows
  on cards, tinted glass buttons, more than one opaque Symaira button per
  screen, `.tint(.red)` on a destructive button, control boundaries in `line`.
- SF Symbol strings where a `SymairaIcon` exists; `.font(.system(size:))`;
  hex colors.
- Settings as a sidebar destination; the appearance control in the toolbar;
  renamed preference keys.
- A fixed window size; content remounted on sidebar toggle; a header that
  grows when the subtitle is missing.
- German defaults in Swift source, untranslated English in German UI, or an
  in-app language switch.

## 15. Known gaps (AppKit side)

Listed so that nobody invents a rule or a component:

- The `battery` glyph is static; level-specific and charging variants or a
  level parameter are not yet available.
- tvOS builds cover SymairaTheme and SymairaKeychain; the SymairaTheme tests,
  including the topography's focus and display-link tests, also run on a tvOS
  simulator in CI. No consumer screen has been verified on tvOS yet (Symaira
  Media is the first, TV-1 to TV-3), and topography cost on Apple TV hardware
  is unmeasured. The macOS workspace and Settings scene remain macOS-only.
- Other Swift modules are not yet covered by tvOS CI. SymairaCLIRunner and
  SymairaDaemonKit process execution, SymairaToolKit binary discovery, the
  SymairaIngestContract CLI adapters, and SymairaUpdateCheck installation and
  subprocess helpers remain macOS-only: tvOS does not provide desktop process
  execution or app installation. Their portable APIs are not excluded.
- No shared helper for `.searchable` placement; products wire it natively.
  Destination commands and the Settings scene use `SymairaCommands` and
  `SymairaSettingsScene` (SHELL-7, SHELL-9).
- No shared table styling or numeric-column helper; products use the native
  `Table` with `.monospacedDigit()`.
- Meters and quiz building blocks beyond the linear bar are not shared yet:
  a circular progress ring, a seven-day activity strip and a selectable answer
  row. One product carries local copies of each; they move into SymairaTheme
  once a second product needs them (two-consumer rule). Until then, compose
  them locally from `SymairaBarColors`, `SymairaTokens` roles and
  `SymairaIconView`, and keep their VoiceOver label and value.
- The onboarding scaffold adoption is documented as a sketch, not as a
  verified consumer. The iOS shell has one verified consumer (Symaira
  Learning: `TabView`, `.symairaTopography(_:)`, `Image(symairaIcon:)`).
