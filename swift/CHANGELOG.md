# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Since 0.20.0 the Swift package is released from `symaira-corekit` together with
the Rust crates (one tag series, `vX.Y.Z`; ADR 0006). Entries up to 0.18.1 are
the releases of the former `symaira-appkit` repository.

## [Unreleased]

## [0.31.4] - 2026-12-15

### Fixed
- `SymairaPrimaryButtonStyle` (also the destructive role) and the opaque
  `SymairaSecondaryButtonStyle` fallback shift their fill while the pointer is
  over them, on macOS and with the iPad pointer; animated with
  `transitionFast`, without animation under Reduce Motion (POINTER-1, #553).
- Accessibility text sizes (A11Y-4, #555): the `SymairaPage` subtitle wraps
  instead of ending in "…"; `SymairaNotice` moves its icon and dismiss button
  into a row above the message, so a long word is no longer broken in the
  middle; `SymairaTypography.micro` (`.sectionLabel`) scales relative to
  `.caption` instead of `.caption2`, which Apple's accessibility audit reports
  as only partially supporting Dynamic Type.

### Changed
- GUIDELINES.md POINTER-1: shared buttons keep the system arrow pointer; the
  pointing hand (`.pointerStyle(.link)`) is reserved for links.

## [0.31.3] - 2026-12-13

### Fixed
- `CosignCLIVerifier` finds a Homebrew or per-user `cosign` in apps started
  from the Finder or the Dock: after the process `PATH` it searches
  `/opt/homebrew/bin`, `/usr/local/bin` and `~/.local/bin`
  (`fallbackSearchDirectories`, overridable in `init`) (#547).

### Changed
- GUIDELINES.md section 13: the manual checklist gains a rendered
  accessibility check for A11Y-4/A11Y-5 with an evidence format (size
  category, width, visible text, VoiceOver, Reduce Transparency, Increase
  Contrast, passed/failed/not run/not applicable); a clean `gui-review.py`
  report no longer stands in for runtime compliance (#550).

## [0.31.2] - 2026-12-09

### Changed
- None in Swift: this release pins `serde` 1.0.230 in the Rust
  workspace and re-registers the frozen evidence. The tag advances so the
  single tag series stays aligned (ADR 0006).

## [0.31.1] - 2026-12-08

### Fixed
- Content actions (`.symairaButtonStyle(.primary/.destructive/.secondary)` in the
  page tier) wrap their label at accessibility text sizes instead of truncating
  it; standard sizes keep one line and the 36 pt height (A11Y-4, #544).

## [0.31.0] - 2026-12-06

### Added
- `Resources/Fonts/GoogleSansFlex.woff2` for web consumers (#541): the bundled
  TTF encoded as WOFF2 without table transforms or metadata (1,453,120 bytes
  instead of 3,910,784). It is excluded from the `SymairaTheme` resource
  bundle; `scripts/encode-web-font.py --check` verifies it against the TTF.

## [0.30.0] - 2026-12-05

### Added
- `SymairaIcon.music` and `SymairaIcon.musicOff` (#535): a single eighth note
  and its slashed variant, drawn in `Brand/Icons/icons.svg` and generated into
  `SymairaIconData.swift`; both render in `SymairaIconView` and
  `Image(symairaIcon:)`.

### Changed
- tvOS topography draws at scale 1 and lets the compositor upscale (#539). The
  shader receives the drawable scale, so terrain, line widths and protection
  margins keep their point geometry. While the display link runs it owns the
  frame: geometry and state refreshes no longer draw a second frame per vsync.

### Fixed
- `CosignCLIVerifier` passes the `verify-blob` subcommand before its flags;
  without it cosign failed with `unknown flag: --certificate` (#538).

## [0.29.0] - 2026-12-03

### Added
- `SymairaCardSection(title:footer:content:)` (#520, E30 C, FORM-1): heading,
  one `.symairaCard()` with `SymairaFormRow`/`SymairaFormDivider` rows and an
  optional caption footer, for a page's scroll view. Initializers take a
  `LocalizedStringKey` or already-resolved strings.
- `.symairaToolbarItem()` (#530, ACTION-5): marks a `ToolbarItem` whose bar
  draws the capsule itself; `.primary`, `.secondary` and `.destructive` then
  render a label-only button (ink or `critical`, press feedback) and `.toolbar`
  a plain one, instead of a second capsule inside the system one. No effect on
  macOS and tvOS window toolbars.
- `SymairaTypography.reading` / `.readingEmphasized` as `.symairaText(.reading)`
  (#531, TYPE-1): Figtree 16 / 450 and 16 / 600, line height 1.5, Dynamic Type
  following `.body`.
- `SymairaTextFieldStyle.symaira(focus:)` (#522, FORM-2): the style owns the
  field's `@FocusState` binding, applies the single `.focused()` for it, and on
  iOS focuses the field when the chrome is tapped. `.symaira(isFocused:)` stays
  read-only; its owner is the host.
- `gui-review.py` (#519): `// gui-review: allow RULE[,RULE] reason` on a
  finding's line or the line above reports that finding as `info` under
  `## allowed` instead of failing `--fail-on error`; a marker without a reason
  or with an unknown rule id suppresses nothing and is a REVIEW-1 finding.

### Changed
- `SymairaFormSection` is a deprecated alias of `SymairaCardSection`; its
  message names the native grouped `Form` for a sheet or Settings (E17) and
  `SymairaCardSection` on a page (#520).
- The `.symaira` text field chrome is the field's whole hit area
  (`contentShape`), so a tap on the padding focuses the field on iOS (#522).

### Fixed
- `SymairaPageEmpty` no longer truncates a message longer than about two lines
  on iPhone widths (#532, STATE-2): the empty state uses the shared state height
  as a minimum and its message wraps fully; loading and error keep the fixed
  height so a state change does not shift the toolbar.
- `SymairaPage` no longer copies `symaira.page.toolbar` onto its controls
  (#526): the toolbar is an accessibility container, so a Button or Menu inside
  keeps its own identifier. `SymairaPageStateFrame` got the same fix, so
  `symaira.page.state` no longer replaces `symaira.page.retry`.
- iOS 26 and later: a `.secondary` sheet-toolbar button marked with
  `.symairaToolbarItem()` no longer draws a second glass capsule inside the
  navigation bar's capsule, nor `.primary` an ink capsule inside it (#530).
- `gui-review.py` reports a `.symaira` field that also carries `.focused(` as
  FORM-2 (#522): the style's own focus binding competed with the host's and
  focus moves failed.

## [0.28.2] - 2026-11-28

### Changed
- iOS: type roles keep the shared scale again (`SymairaMetrics.textScale` is 1),
  so body text is 13.5 pt at the default Dynamic Type size, as before 0.28.0
  (#525, IOS-7). The 15 pt of 0.28.1 still read as too large in dense Symaira
  screens; Dynamic Type still scales every role, and the 0.28.0 line heights stay.

## [0.28.1] - 2026-11-28

### Changed
- iOS: every type role is 15 / 13.5 larger instead of 17 / 13.5, so body text
  is 15 pt at the default Dynamic Type size (#523, IOS-7). The 17 pt of 0.28.0
  read as oversized in dense Symaira screens; Dynamic Type still scales on top.

### Fixed
- `symairaFormRowControl()` changes nothing outside macOS (#524, FORM-10). On
  iOS a grouped form row stacks a wide control under its label, and the
  one-line height let the control overlap the label.

## [0.28.0] - 2026-11-27

### Added
- `SymairaButtonRole.destructive` (#513): `Button(role: .destructive)` with
  `.symairaButtonStyle(.destructive)` draws the primary's 36 pt capsule in
  `critical` with an `on-critical` label (workbench tier: `borderedProminent` in
  the same colors, tvOS likewise). It replaces `.tint(.red)` in ACTION-4 and UI
  catalog E03: the system red put white labels at 3.55:1 (light) and 3.41:1
  (dark), and the token pair reaches 4.81:1 and 8.24:1.
- Token role `control-outline` (#515, `SymairaTokens.controlOutline`,
  `SymairaTheme.controlOutline(for:)`): `#827F78` light, `#74746F` dark, at least
  3:1 against `raised`, `surface` and `canvas`. `build.py` checks it.
- `SymairaMetrics.proseMeasure` (440 pt, about 72 characters of body text) for
  running text (LAYOUT-2, #512) and `SymairaMetrics.textScale` (IOS-7, #516).
- `SymairaTokens.Palette` with every role as a light/dark `Pair`; generated by
  `build.py` like the adaptive colors.

### Changed
- Type roles apply the token line heights to wrapped text (#512, TYPE-5): body
  1.5, caption 1.4 and so on, as extra line spacing over the typeface's own 1.2.
  Single lines and controls keep their height. Products that added
  `.lineSpacing` to role text (symaira-hq) can drop it after the pin update.
- iOS: every type role is 17 / 13.5 larger, so body text is 17 pt at the default
  Dynamic Type size (#516, IOS-7). Spacing, radii and icon sizes are unchanged;
  check iOS layouts at `.large` and accessibility sizes when adopting.
- Symaira text fields and the opaque secondary fallback draw `control-outline`
  instead of `line` (COLOR-4, now in both appearances, #515). Cards, dividers and
  tables keep `line`.
- A Symaira text field in the page tier is 36 pt like the page actions (was
  34 pt, #514). `SymairaNotice` keeps its message within `proseMeasure`;
  `SymairaEmptyState` uses the same metric instead of a fixed 440.
- `SymairaRadius` is the token radius scale at the platform's size:
  `SymairaRadius.card` is 14 pt like `.symairaCard()` (was 16, which only the
  legacy glass card used), and cards scale their radius on tvOS.
- `SymairaTheme.*(for:)` read `SymairaTokens.Palette` instead of keeping their
  own hex copies; a test compares the palette and the type roles with
  `design/liquid-topography/DESIGN.md` (#514).
- Token spec: typography roles carry the Apple names (`title` is now the 20 pt
  Google Sans Flex screen title, the former 14 pt `title` is `subheading`,
  `headline` is `heading`; new `body-medium`, `body-emphasized`, `callout`,
  `micro`). The generated web classes follow (`.sym-type-heading`,
  `.sym-type-subheading`). Button, danger and input components describe the
  shipped capsules and outlines; the custom segment rail is gone (native picker,
  E07); component paddings sit on the 4 pt grid.

### Fixed
- Web catalogue test (#517): the two dialog status checks no longer race the
  queued `close` event under the shader load. They wait for the `role=status`
  region instead of a fixed 200 ms, and the test documents its server root
  (`swift/`, where the fonts live).

## [0.27.1] - 2026-11-26

No Swift changes. The release ships the consumer Dependabot action (root
`CHANGELOG.md`).

## [0.27.0] - 2026-11-26

### Added
- Control tiers (GUIDELINES CTRL-1): `SymairaControlTier` (`page`, `workbench`),
  `.symairaControlTier(_:)` and `SymairaMetrics.workbenchControlHeight`. The
  navigation tier is the workspace shell. `SymairaPage` puts its toolbar in the
  page tier (extra-large controls, glass secondary, opaque primary) and its
  content in the workbench tier: native solid controls in `.large` (28 pt on
  macOS), with `.symairaButtonStyle` as `borderedProminent` in `ink` and
  `bordered`, `SymairaSegmentedControl` at the region's control size and
  `SymairaTextFieldStyle` at 28 pt. Empty-state and retry actions stay page
  actions. Sheets set the tiers themselves (page on the `NavigationStack`,
  workbench on the `Form`).
  Page actions (`.symairaButtonStyle(.primary/.secondary)` in the page tier)
  are 36 pt capsules (`SymairaMetrics.contentActionHeight`, was a 40 pt
  rounded rectangle), the height and shape of the extra-large native controls
  beside them.
  Migration: a `SymairaAppearancePicker` or segmented control in a grouped
  `Form` row is now 28 pt and needs `.symairaFormRowControl()` (FORM-10) to sit
  on the row title.

### Changed
- `.symairaButtonStyle(.secondary)` is native interactive Liquid Glass on
  macOS/iOS 26+ in the primary's geometry (Figtree, capsule); Reduce Transparency and older systems keep the opaque `raised`
  fill. The primary button stays the one opaque Symaira action (UI catalog
  E02 revised D → B in the Soundworks pilot).
- `.symairaButtonStyle(.toolbar)` ignores the environment tint, so a
  window-wide `.tint(SymairaTokens.selected)` no longer turns glass icon
  buttons champagne (COLOR-2).
- `SymairaSegmentedControl` is no longer deprecated: it is the native
  `Picker(.segmented)` with `.tint(SymairaTokens.selected)` and
  `.controlSize(.extraLarge)`, so every segmented control has one 36 pt height
  (`SymairaMetrics.segmentedControlHeight`) and its natural width without
  truncated labels (UI catalog E07 stays B). The system draws the glass rail
  and handles press, drag, keyboard and VoiceOver. `SymairaAppearancePicker`
  uses it. `gui-review.py` reports a bare `.pickerStyle(.segmented)` as FORM-5.
- `.symairaFormRowControl()` centres a control taller than one text line on the
  first line of a grouped `Form` row title (FORM-10); macOS form rows align at
  the top and ignore alignment guides.
- GUIDELINES: FORM-9 (`.controlSize(.extraLarge)` for page toolbar rows, no
  `ViewThatFits` around them), ACTION-5 sheet footers (secondary Cancel,
  primary verb), NN-4/NN-7/MOTION-3 reworded for glass secondary actions.

### Fixed
- `SymairaIconButton` deprecation message names an `Image(symairaIcon:)` label;
  `Label(_:symairaIcon:)` renders blank inside the glass toolbar button (#510).

## [0.26.0] - 2026-11-26

### Changed
- No Swift source changes; the package ships unchanged with CoreKit v0.26.0
  (Rust-only Windows removal, #458).

## [0.25.0] - 2026-11-26

### Added
- `symairaButtonStyle(_:onPressChange:)` and the primary/secondary button
  styles report press and release, so apps can play touch-down haptics without
  their own gesture (#493).
- `SymairaTextField(_:text:prompt:)` draws its placeholder in `ink3` (#502).
- `SymairaTheme.springPress`, `springPop` and `springFill` motion tokens;
  MOTION-5 defines one-shot milestone feedback (#489).
- `scripts/check-strings.py <source-root> <catalog>` fails on missing German
  String Catalog entries; COPY-1 requires English and German following the
  system language (#492).

### Fixed
- Primary and secondary button labels stay on one line instead of breaking
  mid-word in narrow containers; full-width buttons still fill (#507).
- `Image(symairaIcon:)` returns a template image, so native Settings tabs and
  toolbars tint it in dark appearance (#491).
- Inactive dark `SymairaWorkspace` windows use the opaque sidebar, keeping nav
  labels above 4.5:1 (#504).
- `.textFieldStyle(.symaira)` shows the 2 pt focus ring from the field's own
  keyboard focus; `isFocused:` stays as an override (#502).
- `SymairaFormRow` centers trailing switches, segments and fields on the
  label's first line (#503).
- `SymairaProviderSettingsView` asks before removing a saved key (Cancel keeps
  it), is a native grouped form, uses `SymairaNotice` tones and Title Case
  copy in English and German, and pluralizes the model count (#501).
- `gui-review.py` COPY-3 no longer reports Swift ranges such as `2...6`
  between two string literals (#494).

### Changed
- Native Apple controls per the UI catalog decision of 2026-11-25
  (`swift/design/ui-catalog/`): `SymairaAppearancePicker` is a native segmented
  picker with the `selected` tint, `SymairaBadge` drops its outline (tinted
  capsule), `SymairaStatusLabel` shows primary text, `SymairaPageState` loads with
  a native labelled `ProgressView`. GUIDELINES FORM-1/2/5, STATE-1/7, ACTION-4/5,
  LAYOUT-8 and ICON-1/2 now point to native controls; new rule NATIVE-1, enforced
  by `gui-review.py` (replaces the old FORM-1 check).
- `SymairaNotice` defaults to `.neutral`, and `SymairaTone.informative` now
  renders exactly like `.neutral` (`ink-2` plus the info icon). The blue
  `#245C86`/`#8CC8F2` informational hue was not part of the Liquid Topography
  tokens, which allow champagne as the only accent (#505). The case stays for
  source compatibility.

### Deprecated
- `SymairaFormSection`, `SymairaSegmentedControl`, `SymairaFilterMenu`,
  `SymairaSwitchToggleStyle`/`.symairaSwitch`, `SymairaIconButton`,
  `SymairaProgressStyle`, `SymairaLoadingState`, `SymairaSheetScaffold` and
  `SymairaStatTile`. Each deprecation message names the native replacement.

### Fixed
- Design documents agree with each other and with the code again (#505): the
  token specification now describes the `raised` meter groove, the appearance
  control inside Settings only, 14 pt content-action radii and the in-house
  `SymairaIcon` set (SF Symbols only as a stopgap); GUIDELINES COLOR-3 states
  that there is no informational hue; stale `symaira-appkit` names and an SF
  Symbol sample were updated. The control-outline contrast below WCAG 1.4.11
  is recorded as a known gap.

## [0.24.0] - 2026-11-22

### Added
- tvOS: `.symairaTopography(_:animationEnabled:)` mounts the Liquid
  Topography behind a tvOS page, as on iOS (it was iOS-only).
- tvOS: the topography follows the focus engine. The focused item bends the
  contour lines like a pointer and each focus move sends a ripple from it,
  throttled like layout ripples; focus never pins the display rate (TV-2).
- GUIDELINES TV-1 to TV-3: where the tvOS topography goes, focus as the
  pointer, no product-side rescaling.

### Changed
- tvOS: the topography is drawn at `SymairaMetrics.platformScale`: terrain,
  line width, ripples, pointer radius and protection margins are twice their
  point size, matching every other Symaira size from the couch. macOS and iOS
  render unchanged.
- CI runs the SymairaTheme tests on a tvOS simulator as well;
  `scripts/select_ios_simulator.py --platform tvOS` picks an existing Apple TV
  device.

## [0.23.1] - 2026-11-18

### Fixed
- `SymairaIconView` pauses its `TimelineView` once the hover blend or click
  motion has settled. The pause condition was evaluated only when hover or
  click state changed, so every hovered icon kept redrawing at display rate
  until the view was torn down; persistent surfaces such as a notch HUD
  accumulated sustained CPU load.

## [0.23.0] - 2026-11-15

### Added
- `SymairaTextRole.tracking(for:)`: `.secondary` and `.caption` open by
  +0.01em in dark appearance (0.125 pt and 0.115 pt); `.symairaText(_:)`
  applies it. Web: `--sym-tracking-quiet` (0 light, 0.01em dark) on
  `.sym-type-caption` and the new `.sym-text-quiet`; `tokens.css` sets
  grayscale antialiasing (`-webkit-font-smoothing: antialiased`,
  `-moz-osx-font-smoothing: grayscale`) on `body`.
- 18 `SymairaIcon` cases for meanings SymDesk still drew with SF Symbols:
  `blocks`, `usage`, `userVerified`, `userUnknown`, `notificationOff`,
  `journal`, `number`, `previousMatch`, `nextMatch`, `diff`, `embed`,
  `audioOff`, `language`, `invoice`, `receipt`, `tip`, `quote` and `skipped`
  (160 cases in total). Other reported gaps map to existing cases (#485).

### Changed
- Figtree (SIL Open Font License 1.1, unmodified original `Figtree[wght].ttf`
  2.002) replaces Inter for every text except the largest headings:
  `heading`, `subheading`, `readout`, `stat` and all running text, label and
  caption roles. Google Sans Flex (`opsz` 18) stays only on `display`,
  `title` and the wordmark. Same sizes, weights and tabular digits; text
  widths change, so check dense layouts after the pin bump. Web tokens
  (`headline`, `title`, `readout`, `stat`) and the catalogue follow (H1 stays
  Google Sans Flex).
- `SymairaFont.Family.opticalSize` is now `Double?` (`nil` for Figtree, which
  has no optical size axis). `SymairaFont.textFamilyName` is `"Figtree"`.
- `SymairaNotice`, `SymairaLoadingState` and `SymairaLockedLabel` set their
  gray text through `.symairaText(.secondary/.caption)` (same font and colour).

### Removed
- `Inter.ttf`, `Inter-OFL.txt` and `SymairaFont.textOpticalSize`.

### Fixed
- `SymairaIconView`, `Label(_:symairaIcon:)` and `SymairaIconButton` scale
  their icon with Dynamic Type relative to `.body`; `size` is the base size at
  the default text size (#484).
- `SymairaPage` without a toolbar no longer reserves the empty 44 pt toolbar
  row and its gap (#488).
- `gui-review.py` STATE-1 accepts an `accessibilityLabel` on the same line as
  `ProgressView()` (#481).

## [0.22.4] - 2026-11-14

### Fixed
- `TopoMetalPipeline` compiles in Xcode 26.6 Release (whole-module) builds:
  the render encoder is no longer captured in `withUnsafeBytes` closures, which
  that compiler rejected as "sending 'encoder' risks causing data races". The
  fragment buffers and their byte lengths are unchanged (#486).

## [0.22.3] - 2026-11-13

### Changed
- tvOS: `symairaButtonStyle(.primary/.secondary/.toolbar)` uses the system
  `borderedProminent` and `bordered` styles, so the remote's focus is visible.
- tvOS: `SymairaPage` toolbar and content and every `symairaCard` are focus
  sections.
- `SymairaIconView` and `SymairaIconButton` default sizes and the switch track
  follow `SymairaMetrics.platformScale` (doubled on tvOS only).

## [0.22.2] - 2026-11-13

### Changed
- tvOS: every Symaira size doubles through the new
  `SymairaMetrics.platformScale` (`SymairaSpacing`, `SymairaRadius`,
  `SymairaMetrics`, `SymairaPageLayout` and the bundled font roles). macOS and
  iOS are unchanged (factor 1).

## [0.22.1] - 2026-11-13

### Changed
- The native Liquid Topography (macOS, iOS, tvOS) draws in two passes: the
  height field once per 4 pt grid cell into a small `r32Float` texture, then
  the contour lines per device pixel from a cubic B-spline through that grid,
  with its analytic slope in place of the finite differences. On an Apple M4
  Pro GPU at iPhone 17 size (1206 × 2622 px, six cards, two ripples) a frame
  takes 0.26 ms instead of 1.88 ms. Lines stay within one or two device pixels
  of the per-pixel field (`TopoRenderCostTests`). Not measured on a physical
  iPhone (#482).
- Ripples run at the display maximum until they fade; at the 20 fps idle cap
  they jumped 9 pt per frame. The idle drift stays at 20 fps (#482).

### Fixed
- The Metal surface no longer blocks the main thread waiting for a drawable:
  at most two frames are in flight, and a frame beyond that is skipped and
  redrawn once the GPU frees up. On iOS `allowsNextDrawableTimeout = false`
  made `nextDrawable()` wait without a time limit (#482).
- `SymairaSettingsButton` shows the gear on iOS. Toolbars there draw only an
  `Image` icon, so the bar showed the word "Settings" instead (#482).

### Documentation
- IOS-6 covers toolbar items as well as tab bar items.

## [0.22.0] - 2026-11-12

### Added
- `SymairaStatTile`: the shared dashboard summary tile (value in
  `SymairaTypography.stat`, label, optional detail, optional card surface) with
  one combined VoiceOver element (#476).
- `SymairaBarColors.trackOutline` and a `track:` parameter on
  `SymairaProgressStyle.init` (source compatible).

### Changed
- The empty meter track is a quiet groove: `SymairaBarColors.track` is now
  `raised` with a 1 pt `line` outline instead of `ink3`, so a meter at 0 % no
  longer reads as full on `surface` in dark or light (#476).
- The iOS and tvOS Liquid Topography no longer ticks a SwiftUI `TimelineView`
  at 20 fps, which re-evaluated the view and built a new `Shader` on the main
  thread every frame. `SymairaTopoView` now renders through the same
  `CAMetalLayer` pipeline as macOS, driven by a `CADisplayLink`
  (`preferredFrameRateRange`: 20 fps idle, up to the screen's
  `maximumFramesPerSecond` while interactive). Protected-zone changes while
  scrolling redraw the surface natively instead of re-evaluating SwiftUI.
  Reduce Motion, `animationEnabled: false`, Low Power Mode and a backgrounded
  scene keep the field static; leaving the window invalidates the display
  link. macOS behavior is unchanged; frame integration, input observation and
  the pause rules now live in a shared driver. Not measured on a physical
  iPhone (#477).

### Documentation
- GUIDELINES section 15 lists the circular ring, week strip and answer row as
  known gaps until a second product needs them.

## [0.21.0] - 2026-11-10

### Added
- Shared animated icons: `operate`, `restart`, `memory`, `battery`,
  `keepAwake`, `expired` and `externalDrive`.
- ICON-4 documents and checks the menu-safe `Image(symairaIcon:)` label.
- tvOS 17 support and simulator build coverage for SymairaTheme and SymairaKeychain.

### Changed
- The package directory inside CoreKit is `swift/` (formerly `appkit/`).
  No consumer change.

### Fixed
- Switch toggles honor hidden labels while retaining their accessibility name;
  macOS 14, iOS 17 and tvOS 17 use the native switch because their SwiftUI
  does not expose label visibility to custom styles.
- Fast-exiting daemons cannot overwrite their terminal state with a late
  running state; lifecycle tests no longer depend on short sleeps (#473).

## [0.20.0] - 2026-11-10

### Breaking
- The package moved into `symaira-corekit` (ADR 0006). Depend on
  `https://github.com/danieljustus/symaira-corekit.git` with `exact: "0.20.0"`
  and reference products with `package: "symaira-corekit"`. Product and module
  names are unchanged; there are no source changes since 0.18.1.
- The `SymairaTheme` resource bundle is now
  `symaira-corekit_SymairaTheme.bundle`. Packaged apps must embed it under that
  name; `SymairaThemeResources` looks it up in `Contents/Resources`.

### Changed
- Contract tests read the canonical CoreKit `contracts/*.json` directly; the
  vendored `contracts/` copies are gone.
- CI runs in CoreKit's `swift.yml`; the root `Makefile` gains `swift-build`,
  `swift-test`, `swift-lint` and `swift-format`.

## [0.18.1] - 2026-10-29

### Added
- `View.symairaTopography(_:animationEnabled:)` (iOS): mounts the topography
  behind an iOS page with the shared coordinate space and `.topoProtected()`
  environment, the counterpart of `SymairaWorkspace(topography:)`.
- `Image(symairaIcon:size:scale:)`: a static template image of a `SymairaIcon`
  in its rest pose for places that render only `Image`, such as iOS tab bars.
  `Label(_:symairaIcon:)` inside `.tabItem` showed no icon.
- `GUIDELINES.md` IOS-5 and IOS-6; MOTION-1 names the iOS entry point.

## [0.18.0] - 2026-10-28

### Added
- `SymairaIconButton` and `Label(_:symairaIcon:)` accept an already-resolved
  `StringProtocol` title (shown verbatim), next to the existing
  `LocalizedStringKey` initializers.
- Inter (SIL Open Font License 1.1, unmodified original `Inter[opsz,wght].ttf`)
  ships in `SymairaTheme` next to Google Sans Flex. `SymairaFont.Family`
  (`.brand`, `.text`), `SymairaFont.isAvailable(_:)` and a `family:` parameter
  on `SymairaFont.font(...)` and `ctFont(...)` (default `.brand`) select it.
- `GUIDELINES.md`: the Symaira Interface Guidelines. Ninety numbered rules
  for shell and navigation, layout, states, actions and dialogs, forms, color,
  typography and icons, motion, keyboard and accessibility, copy and iOS, each
  mapped to the `SymairaTheme` API that implements it, plus a screen card,
  a review contract, anti-patterns and the known AppKit gaps.
- `scripts/gui-review.py`: mechanical review of product Swift sources against
  the guidelines (`file:line - RULE-ID severity message`, JSON output,
  `--fail-on`, `--self-test`). CI runs the self-test.
- `AGENTS.md` and `README.md` route GUI work through the guidelines.
- `SymairaPage`, `SymairaPageState`, `SymairaPageEmpty`, `SymairaPageLoadState`
  and `SymairaSheetScaffold`: shared page and sheet scaffolds promoted from
  Symaira EraseMe. Loading, failure and empty states share one fixed height
  (`SymairaPageLayout.stateHeight`, scaled with Dynamic Type), so a state change
  never shifts the toolbar; sheets get a Close icon, scrolling content and a
  secondary/primary footer with Esc and Return (#186).
- `SymairaCommands(destinations:selection:)` (macOS): a native Navigate menu
  that binds ⌘1 to ⌘9 to the product's sidebar selection, and
  `SymairaSettingsScene { }` plus `SymairaSettingsButton()`, which opens that
  scene directly (#187). `scripts/gui-review.py` accepts these helpers for
  SHELL-7, SHELL-9 and KEY-1.
- `SymairaKeychainStorage` and a `storage:` parameter on both `SymairaKeychain`
  initializers. `.loginKeychain` stores items in the file-based login keychain
  so unsandboxed Developer ID apps without the `keychain-access-groups`
  entitlement can persist credentials; `.dataProtection` stays the default.
  The login keychain accepts only `accessControl: .none` and performs no
  legacy migration (#178).

### Changed
- Running text, labels and captions now use Inter instead of Google Sans Flex,
  which was hard to read at 11 to 14 pt. Display, titles, headings, `readout`
  and `stat` stay Google Sans Flex (`opsz` 18). Inter uses its text optical
  size `opsz` 14 and the weights 450 (`body`, `callout`, `caption`),
  550 (`bodyMedium`, `label`) and 600 (`bodyEmphasized`, `micro`). Both fonts
  are OFL, so they can be used commercially on every platform; SF Pro was
  rejected because Apple licenses it only as the system font on Apple devices.
  Web tokens add `--sym-font-text` and `--sym-opsz`, `.sym-font-brand` and
  `.sym-font-text`; the design tokens, `GUIDELINES.md` TYPE-1/TYPE-3 and the
  live typography check follow.
- A save or read that fails with `errSecMissingEntitlement` (-34018) now names
  the missing entitlement and the `.loginKeychain` alternative in its error
  description (#178).

### Fixed
- Remaining fixed English copy in shared components is localized (English and
  German): sheet Close and default Cancel, notice Dismiss, page Retry,
  `SymairaLockedLabel` default, Settings button, appearance picker/menu and
  `SymairaAppearance.title`, the Navigate menu, onboarding step/Back/Skip/Next/
  Finish, and the provider settings views (own `Localizable.strings` in
  `SymairaProviderKit`). A successful model refresh is no longer coloured as an
  error; the status colour no longer depends on the English message text (#197).
- The native sidebar resize splitter and the sidebar toggle no longer hardcode
  English: their accessibility labels and tooltips resolve from the package's
  new `Localizable.strings` (English and German, English fallback). Role,
  identifier and keyboard behavior are unchanged (#195).
- The macOS Liquid Topography no longer re-lays out the whole window on every
  animation frame. It renders through its own `CAMetalLayer` with a native
  frame timer (20 fps, display rate while the pointer is over it), so ticks
  never update the SwiftUI graph. In a 1000x700 workspace with a 200-row list,
  outer layout passes fell from 557-746 to 0 per 17 s. Protected zones,
  appearance, pointer interaction, Reduce Motion, Low Power and window
  occlusion behave as before; iOS keeps the SwiftUI shader path (#184).
- `SymairaLockedLabel` defaults to the English "Locked" and draws
  `SymairaIcon.lock`; `SymairaSettingsButton` draws `SymairaIcon.settings`
  instead of the SF Symbol gear (#185).
- `DaemonSupervisor` no longer drops output that a process writes right
  before it exits: the log stream ends only after stdout and stderr reached
  EOF (bounded by two seconds, so a descendant holding a pipe cannot block it).
  Lines split across read chunks are reassembled instead of being reported as
  two lines (#188).
- The `ToolDetector` concurrency tests (sliding window, slow tool not
  serializing others) order their fake handshakes with marker files instead of
  sleep durations and elapsed-time bounds, so a loaded runner cannot fail them
  (#181).
- CI drops a persistent build description that still points at a Metal
  toolchain mount from before a runner reboot (#182).

## [0.17.1] - 2026-10-20

### Fixed
- Secondary buttons and segment rails are visible on the light canvas. Light
  `raised` equals `canvas`, so controls placed straight on the page (refresh,
  Retry in empty states, toolbar segments) disappeared; they now carry a 1 pt
  `line` outline in light appearance. Dark appearance is unchanged.
  `SymairaTheme.raisedOutline(for:)` exposes the rule.

## [0.17.0] - 2026-10-20

### Breaking
- `SymairaTokens.Topo.bandAlpha` is removed.

### Fixed
- The topography no longer draws faint shading edges along single contour
  lines. A per-level tint (`floor(height) * bandAlpha`) brightened the surface
  in steps, also cut by the protection mask and basin ellipse. Between the
  lines the surface is now plain `canvas` (Apple and web).

## [0.16.1] - 2026-10-20

### Changed
- Icons in Symaira buttons, navigation buttons and filter menus react to the
  whole control: hovering anywhere over it previews the motion, pressing it
  plays the full motion. Navigation icons no longer animate on selection
  changes, so only the destination being clicked moves, not the one being
  deselected.
- `SymairaAppearancePicker` uses `SymairaSegmentedControl` instead of the native
  segmented picker, which showed the system accent colour and a duplicate label.

## [0.16.0] - 2026-10-20

### Added
- `SymairaNavigationButton(_:icon:isSelected:showsLabel:action:)`,
  `SymairaEmptyState(icon:title:message:)` and `SymairaBadge(_:tone:icon:)`
  take a `SymairaIcon`, so sidebars, empty states and badges use the animated
  in-house set instead of SF Symbols. Navigation icons play their click motion
  when the destination becomes selected. The `systemImage:` initializers stay.
- `SymairaTone.symairaIcon` maps each tone to its Symaira icon.
- `SymairaFilterMenu`: a filter dropdown with the `SymairaTextFieldStyle`
  silhouette (height, fill, radius, border) and an animated chevron. A
  non-default choice is marked with the `selected` border.

### Changed
- `SymairaNotice` shows its tone and dismiss button with Symaira icons.

## [0.15.2] - 2026-10-20

### Fixed
- The topography follows the pointer again when host content covers the whole
  workspace panel. SwiftUI hover on the background view never fired under
  scroll views, so the pointer response was dead in real apps. A
  non-consuming window event monitor now tracks movement and clicks, and a
  tracking area clears the pointer when it leaves the panel.
- Pointer interaction is smooth: while the pointer is over the surface the
  topography renders at the display's frame rate instead of the 20 fps idle
  cap, which returns as soon as the pointer leaves.

### Changed
- Every topography mount (new window, returning to a page) starts at a random
  slice of the noise field, so the terrain differs each time (Apple and web).

## [0.15.1] - 2026-10-17

### Fixed
- SymairaTheme compiles again with Swift 6.0/6.1 (Xcode 16) toolchains:
  `Label(_:symairaIcon:)` is `@MainActor` and the topography hover velocity
  uses explicit `Double` arithmetic.

## [0.15.0] - 2026-10-17

### Added
- `SymairaIcon`: 135 in-house icons for the whole ecosystem, rounded with a
  2 pt stroke and licensed for every platform. Parts animate on hover and click
  in `SymairaIconView`, `SymairaIconButton` and `Label(_:symairaIcon:)`. Static
  SVGs, web CSS and a JSON motion spec are generated from
  `Brand/Icons/icons.svg`.

### Fixed
- Packaged apps resolve the SymairaTheme bundle under `Bundle.main.resourceURL`
  before `Bundle.module`, so fonts and the Metal library never load from the
  SwiftPM build cache (#169).
- Topography protection redraws on layout changes while paused. AppKit-hosted
  macOS windows use native visibility rather than a permanently-background
  scene phase; ripple ages stay nonnegative after scrolling (#165).
- Shared typography now responds to live iOS Dynamic Type changes, including
  the missing-font fallback, while preserving Google Sans Flex, `opsz` 18,
  approved weights and tabular digits (#163).
- `make lint` now resolves `swift-format` through the selected Xcode before
  trying PATH, and fails on a missing formatter or any lint finding (#161).
  A shared four-space formatting configuration, `make format`, isolated
  Makefile regressions and the same strict CI gate prevent silent skips.
  Swift sources and the design-token generator now follow that configuration.
- UI smoke tests now render through the native test host on the main actor
  instead of reading an uninstalled SwiftUI view's body (#162). Decode-error
  test helpers and README examples also consume their results explicitly.

### Added
- Shared workspace foundation (#166): `SymairaWorkspace`, `SymairaSidebarState`
  and `SymairaSidebarToggle` own rounded inset macOS chrome, native drag resizing
  and a collapsible icon rail without remounting content. `.topoProtected()`
  consumes the workspace model without app-local environment plumbing.
- Shared `SymairaNavigationButtonStyle`, `SymairaBarColors`,
  `SymairaProgressStyle`, `SymairaAppearance` and `SymairaAppearanceMenu`.
  Appearance persistence keys and product/domain actions stay in the host.
- [Workspace usage and rule inventory](docs/workspace-foundation.md), including
  library-first ownership of future design rules and explicit consumer adoption.
- **Liquid Topography** design system: `design/liquid-topography/` holds the
  source of truth (`DESIGN.md`, `topo.json`), the token generator
  (`build.py`, 34 WCAG contrast checks in light and dark), the WebGL2 web
  component and a native macOS demo.
- `SymairaTokens`: generated adaptive colors, radii, spacing and topography
  parameters.
- `SymairaTopoView` + `SymairaTopoModel`: reactive topography background
  (Metal shader bundled as `default.metallib`). Reacts to app state
  (`idle`/`thinking`/`problem`/`input`), pointer hover/click/press/drag, layout
  changes and sidebar toggles. `.topoProtected(in:)` keeps text and controls
  line-free. Respects Reduce Motion and Low Power Mode.

### Changed
- **Visual:** primary/secondary content actions now share font, horizontal
  padding and minimum height (40 pt macOS, 44 pt iOS). Switching action roles
  retains geometry and still changes colors. Stateful titles reserve their
  label area in the host. Compact native toolbar buttons are unchanged.
- **Breaking (visual):** `SymairaTheme.backgroundPrimary/Secondary`,
  `surfaceOpaque` and `foreground*` now return the gray Liquid Topography
  palette instead of the warm champagne/black palette. Fixed legacy constants
  (`bgDark`, `goldPrimary`, …) are unchanged.
- **Breaking (API):** typography values and `SymairaFont.font(...)` now return
  view-resolved `SymairaFontRole` recipes instead of fixed `Font` values.
  Ordinary `.font(SymairaTypography...)` and `.symairaText(...)` calls remain;
  explicit `Font` storage and `Text` return types must migrate. See
  [typography migration and native regression](docs/typography.md).
- New `SymairaTheme.accent(for:)` for the champagne accent.
- **Approved palette and typography (Cockpit design pilot, revision 08):**
  - Google Sans Flex is the brand and UI typeface. The unmodified variable
    font ships in `SymairaTheme` with its OFL licence and trademark notice;
    `SymairaFont` registers it per process and fixes the optical size at
    `opsz` 18, because automatic optical sizing widened small UI text by 5 to
    8 %. `SymairaTypography` roles now use it (system font fallback).
  - Light-mode selection uses ink instead of pale champagne (1.2:1 → 15.7:1).
    New adaptive roles `selected`, `onSelected`, `focus`, `warning`,
    `onCritical`; light mode has its own `ink-3` and status colours.
  - New components: `SymairaSegmentedControl`, `.symairaSwitch` toggle style,
    `.symairaCard()`, `SymairaLockedLabel`. Primary buttons are opaque ink,
    secondary buttons opaque `raised`; only toolbar buttons use Liquid Glass.
  - Design kit: 52 contrast checks in `build.py`, Google Sans Flex in
    `tokens.css` and the catalogue (`opsz` fixed with `!important`, since any
    `font` shorthand resets it).

## [0.14.2] - 2026-08-30

### Added
- `MCPToolAnnotations` lets MCP tools declare `readOnlyHint`,
  `idempotentHint`, `openWorldHint`, and `destructiveHint` using the MCP wire
  format, while omitting the `annotations` field when no hints are set.
- `SymairaToolRegistry` now registers `symroom` through the `symdesk`
  Homebrew formula, matching the binary's distribution path.

### Changed
- The tool-registry documentation now reflects the current independent-binary
  and MCP-subcommand boundaries.

## [0.14.1] - 2026-08-28

### Added
- `SymairaUpdateCheck` now preserves and verifies release assets through the
  update cache, with shared helpers for cosign artifacts.
- `SymairaSecretRedactor` centralizes redaction of provider and CLI secrets.
- Tool detection uses a sliding concurrency window and caches unchanged
  binary-signature checks.

### Changed
- CLI output truncation is synchronized across concurrent readers.
- Keychain saves preserve existing values on failed updates, and provider
  credential reads/writes use bounded verification timeouts.

### Removed
- The inert automatic-installation preference was removed from update checks.

### Security
- PKCE S256 hashing now uses the platform crypto implementation, with the
  Swift Crypto fallback retained for supported toolchains.

## [0.14.0] - 2026-08-26

### Added
- `SymairaKeychain.read(key:timeout:)` — bounded read for headless
  contexts (a wedged `securityd` degrades to "no credential" instead of
  freezing the process; the pattern symtune hardened in #358).
- `SymairaKeychain.saveVerified` — save with read-back verification
  (catches signing-identity ACL mismatches on locally built unsigned
  apps immediately).
- `SymairaProviderCredentialStore.save` now uses the verified save path.

## [0.13.0] - 2026-08-26

### Added
- `SymairaProviderKit`: shared provider settings layer seeded from the
  former terminal ProviderKit (#119). `SymairaProviderCatalog` (bundled
  descriptor registry incl. `custom`/local), `SymairaProviderStore`
  (selection, base-URL override, model, credential reference,
  connection state), `SymairaProviderCredentialStore` (keychain-backed
  credential storage with reference-based resolution), reusable views
  `SymairaProviderPicker` and `SymairaProviderCredentialField`, plus
  OAuth support for providers that need it.

### Changed
- `Package.swift` drop-in consumers can now pin 0.13.0 and use the
  provider layer instead of app-local API-key UI.

## [0.12.0] - 2026-08-26

### Added
- `SymairaKeychain` gained biometry-bound storage: a
  `SymairaKeychainAccessControl` policy (`none`, `devicePasscode`,
  `biometryCurrentSet`) can gate stored items, so secrets invalidate when the
  user's biometric enrollment changes. `save(_:key:requireUserPresence:)`
  remains available and now maps to `.devicePasscode` (#115).

### Changed
- `Package.swift` declares per-product iOS availability, so iOS clients only
  see modules that are actually supported on iOS; CI verifies this with an
  iOS Simulator SDK build (#115).
- `UpdateChecker` suppresses the v0-major update gap: pre-1.0 apps no longer
  see a major-version jump (e.g. `0.11.0` → `1.0.0`) as an available update
  (#118).
- The package consumes corekit's cross-language contract fixtures
  (`contracts/*.json`) in its test suite, keeping the Swift implementation
  aligned with the Go contract tests (#117).
- `SymairaToolRegistry`: dropped symvibe from the tool registry after the
  product was discontinued — the install UI no longer offers a tile for the
  removed Homebrew formula.

## [0.11.0] - 2026-08-24

### Added
- `SymairaTool.deprecated` (`String?`) and `SymairaTool.isDeprecated` (`Bool`):
  12 tools that have been absorbed into symbrain, symdesktop, symbrowse, or
  symcockpit are now marked `deprecated` in `SymairaToolRegistry`, so client
  UIs can show migration hints instead of offering a reinstall.
  `SymairaToolRegistry.active` filters to non-deprecated entries.
  `SymairaBrowse` and `SymairaCockpit` were also added as active tools (#103).

### Changed
- `SubprocessRunner` gained `runAsync`/`runCheckedAsync` variants that
  hop onto a background `DispatchQueue` via `withCheckedThrowingContinuation`,
  preventing async call sites (`CosignCLIVerifier.verifySignature`,
  `AppInstaller`) from parking cooperative-pool threads for the subprocess
  lifetime.  `AppInstaller.installDMG`/`installZip` and the corresponding
  `UpdateApplier` public wrappers are now `async` (#94).

## [0.10.0] - 2026-08-13

### Added
- `SymairaKeychain.save(_:key:requireUserPresence:)` — opt-in user-presence
  access control via `SecAccessControlCreateWithFlags` /
  `kSecAccessControlDevicePasscode`. Existing `save(_:key:)` is unchanged and
  fully backward compatible (#82).

### Changed
- Asset downloads now stream to a temp file instead of buffering up to 1 GiB
  in memory; SHA256 is computed incrementally and the progress callback fires
  per chunk. `UpdateApplier` was split into focused internal helpers
  (`AssetDownloader`, `ChecksumManifest`, `Cosign`, `AppInstaller`,
  `InstallMethod`, `UpdateApplierError`) — no public API change (#83).

### Security
- `CLIRunnerError.redactedForUser` now also redacts provider-prefixed token
  shapes whose separators defeat the length-based patterns: GitHub tokens
  (`ghp_`/`gho_`/`ghu_`/`ghs_`/`ghr_` and fine-grained `github_pat_`), Slack
  `xox*` tokens, Stripe `sk_live_` keys, AWS access key IDs (`AKIA`/`ASIA`),
  and dotted three-segment JWTs. Previously these could leak into user-facing
  error descriptions when a CLI printed them to stderr.

### Fixed
- README: the Modules table now lists `SymairaMCP`.
- Issue templates: removed the contact link pointing to the repo's disabled
  Discussions tab.

## [0.9.2] - 2026-08-12

### Fixed
- `SymairaNotice` no longer blanks the window when its `message` wraps. The
  message was laid out with `.fixedSize(horizontal: false, vertical: true)`
  next to a `Spacer(minLength: 0)`; inside a `NavigationSplitView` detail
  column on macOS 26 that combination has no solution, and the resulting
  split view grew to several thousand points tall, pushing every column —
  sidebar included — off-screen. The message now takes its width from the
  container (`.frame(maxWidth: .infinity, alignment: .leading)`) and the
  `Spacer` is gone. Error text wraps by nature, so every client that surfaces
  errors through `SymairaNotice` was exposed (#68).

## [0.9.1] - 2026-08-07

### Added
- `MCPError` now carries an optional machine-readable `data` payload
  (`MCPJSONValue`), which `MCPServer` encodes into the JSON-RPC `error.data`
  field of `-32603` responses. Handlers can classify failures (e.g.
  `operation_failed` vs `invalid_argument`) without parsing human-readable
  text.

## [0.9.0] - 2026-08-07

### Added
- `SymairaToolRegistry` now registers `symbrain` and `symrelate`. `symrelate`
  exposes a plain `mcp` subcommand and is registered with `mcpArgs: ["mcp"]`;
  `symbrain`'s server requires a runtime `--profile` argument, so its entry
  declares `supportsMCP: false` rather than advertising an invocation that
  always fails (#62).

### Fixed
- `MCPStdioTransport` rejects oversized newline-less lines: the injectable
  `maxLineSize` (default 50 MB) bounds line buffering, so a malformed or
  malicious message cannot cause unbounded allocation (#63).

## [0.8.1] - 2026-08-06

### Added
- `MCPJSONSchemaProperty` now carries JSON Schema `minimum`/`maximum` numeric bounds, so consumers can advertise safe ranges (e.g. brightness 0.0–1.0, charge limit 50–100) in their `tools/list` schemas (consumer follow-up of #55).

## [0.8.0] - 2026-08-06

### Added
- `SymairaMCP` module: shared typed JSON-RPC/MCP stdio server
  (`MCPServer.withMethodHandler(_:)`, `MCPStdioTransport`, and the MCP wire
  types `MCPTool`, `MCPCallToolResult`, `MCPInitializeResult`, …), zero
  third-party dependencies — so client apps can stop hand-rolling their own
  MCP servers (follow-up of #55).

### Fixed
- `UpdateApplier`: cosign subprocess errors now bound stderr in the
  user-facing error message instead of dumping unbounded output.
- Restored the iOS platform declaration for package consumers.

### Changed
- `UpdateApplier` subprocess calls now run with explicit timeouts
  (loose-coupling rule).

## [0.7.0] - 2026-08-01

### Added
- `SymairaTypography`: canonical type scale (`display`, `title`, `heading`,
  `subheading`, `body`, `bodyEmphasized`, `bodyMedium`, `callout`, `caption`,
  `label`, `micro`, `mono`, `monoSmall`). Every entry is built from a Dynamic
  Type text style, so client text scales with the system setting.
- `SymairaTextRole` and `View.symairaText(_:respectsForeground:)`: apply font,
  tracking, and foreground colour together, so type and contrast cannot drift
  apart per app.
- `SymairaTextFieldStyle` plus `.symaira` / `.symaira(isFocused:)` shorthands —
  warm surface, glass border, gold focus ring, Increase Contrast aware.
- `SymairaFormSection`, `SymairaFormRow`, `SymairaFormDivider`: the settings and
  detail scaffold the client apps have been rebuilding individually.
- `SymairaStatusDot` and `SymairaStatusLabel`: tone-coloured status that always
  carries a text or accessibility label, never colour alone.
- `SymairaMetrics.emptyStateSymbolSize` token for the empty-state illustration.
- `SymairaOnboardingStep`, `SymairaOnboardingFlow`, and `SymairaOnboardingScaffold`:
  a product-independent multi-step onboarding scaffold. Step identity is
  protocol-based (`Hashable`/`Identifiable` plus an explicit `order`) so an
  enum, an `Int` index, or a bespoke struct can all conform; the flow is a
  pure, testable state machine (advance/retreat/skip/finish) and the SwiftUI
  scaffold owns chrome, keyboard navigation, and VoiceOver
  announcements/focus, leaving step content to the client.

### Changed
- Feedback and control components now draw their fonts from `SymairaTypography`
  instead of inline `Font` literals.
- `SymairaNotice` message and `SymairaLoadingState` text move from `.subheadline`
  to the scale's `callout` role — a small size increase, applied deliberately so
  secondary text is one size across the library.

## [0.6.1] - 2026-07-30

### Fixed
- iOS compatibility: guard macOS-only types with `#if os(macOS)` in `CLIRunner`,
  `UpdateApplier`, `CosignCLIVerifier`, `CosignConfig`, `SymingestReOCRClient`,
  `SymingestRulesClient` — enables iOS cross-compilation of the package
- `UpdateChecker`: use `cachesDirectory` on iOS for disk cache path
- `detectInstallMethod`: check original path patterns before symlink resolution
  to correctly classify `/usr/local/bin/` as direct download
- PEM redaction regex: use `\s` instead of `\\s` in character class for correct
  multi-line PEM block matching

### Changed
- Remove `.iOS(.v17)` from package platforms — repository uses macOS-only APIs
  in most targets
- Remove `ios-build` CI job (no longer applicable)
- Tag convention documented: no `v` prefix since 0.3.0. Earlier tags
  (`v0.1.0`–`v0.2.3`) use the `v` prefix and are retained for
  historical reference.

### Security
- Add `permissions: read-all` to CI workflow (least privilege)
- Enable private vulnerability reporting
- Configure CodeQL default setup (Swift analysis)

### Added
- `CONTRIBUTING.md` with PR/code guidelines and tag convention
- Issue templates: bug report, feature request, config.yml
- Pull request template with checklist
- `SECURITY.md` for supported versions and reporting policy
- `dependabot.yml` for GitHub Actions dependency updates
- `CHANGELOG.md`: Unreleased section documenting tag convention

## [0.6.0] - 2026-07-29

### Added

- `UpdateApplier`: download, SHA256-verify, and bundle-install pipeline (Swift port from `corekit/updateapply`)
- `AppUpdateStatus.installing` and `readyToRelaunch` states for GUI update flows
- Cosign keyless signature verification and Homebrew installation detection in `UpdateApplier`
- `AutoUpdatePreferenceStore` with `checkOnLaunchIfEnabled()` launch hook
- CI: iOS build job and Swift 6.2+ toolchain job
- `CHANGELOG.md` with entries for all published tags
- `CLIRunner.augmentedEnvironment(_:)` — shared PATH augmentation helper

### Changed

- CI now runs the XCTest suite on pull requests (was build-only)
- `SymairaDaemonKit` depends on `SymairaCLIRunner` for shared PATH logic
- Tool detection runs handshakes concurrently (bounded to 4) with per-binary caching

### Fixed

- DaemonSupervisor restart race: stale termination handlers no longer tear down new sessions
- Keychain items now use data-protection keychain and device-bound accessibility
- CLI binary provenance verified via code-signature check before execution
- Raw subprocess stderr no longer interpolated into user-facing error messages
- Subprocess output buffering capped at 16 MiB with truncation flag
- Duplicated Ingest contract decode paths consolidated; force-unwrap removed

### Security

- Reject binaries in non-root-owned or group/world-writable directories
- Secret shapes (PEM blocks, long tokens, key-prefixed values) redacted from error messages

### Breaking

- Keychain storage migrated to data-protection keychain — existing items are migrated on first access but consumers should verify access patterns after updating

## [0.2.3] - 2026-07-27

### Fixed

- Switch `DaemonSupervisor` lock to `NSRecursiveLock` to prevent deadlock in `start()`

## [0.2.2] - 2026-07-23

### Added

- `SymairaUpdateCheck`: GitHub latest-release checker with disk cache and stable-semver comparison, lifted from `symaira-desktop`

## [0.5.0] - 2026-07-21

### Added

- `SymairaTheme`: adaptive Apple UI foundation with Liquid Glass, materials, and accessibility fallbacks
- `symmeet` tool entry in `SymairaToolRegistry` with schema-1 handshake test

### Fixed

- Harden daemon and ingest contracts

## [0.4.0] - 2026-07-12

### Added

- ReOCR JSON contract client in `SymairaIngestContract`

## [0.3.0] - 2026-07-12

### Added

- `SymairaIngestContract` module: JSON contract clients for `symingest` rules and mail configuration

## [0.2.1] - 2026-07-10

### Fixed

- Reject bundle's own executable in `BinaryLocator` to prevent false-positive tool detection

## [0.2.0] - 2026-07-06

### Added

- `SymairaDaemonKit` module with `DaemonSupervisor` for launching and supervising long-running Symaira core daemon processes
- iOS platform support

### Breaking

- `SymairaDaemonKit` introduces new public API surface; downstream consumers must add the module to their target dependencies if they use daemon supervision

## [0.1.2] - 2026-07-06

### Added

- `symdesk` tool entry in `SymairaToolRegistry`

### Fixed

- `symingest` MCP server detection (exposes an MCP server since v0.6.0)

## [0.1.1] - 2026-07-06

### Added

- `CLIRunner` now accepts an `environment` parameter that is merged over the inherited environment

## [0.1.0] - 2026-07-03

### Added

- Initial release of SymairaAppKit — shared Swift foundations for Symaira macOS clients
- `SymairaTheme`: Cross-platform design foundation with adaptive Symaira tokens, Apple materials and Liquid Glass, backgrounds, surfaces, controls, feedback states, and accessibility-aware fallbacks
- `SymairaCLIRunner`: Subprocess execution for Symaira CLIs with mandatory timeout, stderr capture, snake_case JSON decoding, and unified `CLIRunnerError`
- `SymairaToolKit`: `SymairaToolRegistry` (single source of truth for all tools), `BinaryLocator`, `ToolDetector` with `version --json` schema handshake
- `SymairaKeychain`: Keychain wrapper, service-namespaced `dev.symaira.<app>`

[0.9.0]: https://github.com/danieljustus/symaira-appkit/compare/0.8.1...0.9.0
[0.9.1]: https://github.com/danieljustus/symaira-appkit/compare/0.9.0...0.9.1
[0.9.2]: https://github.com/danieljustus/symaira-appkit/compare/0.9.1...0.9.2
[0.10.0]: https://github.com/danieljustus/symaira-appkit/compare/0.9.2...0.10.0
[0.11.0]: https://github.com/danieljustus/symaira-appkit/compare/0.10.0...0.11.0
[Unreleased]: https://github.com/danieljustus/symaira-appkit/compare/0.18.0...HEAD
[0.18.0]: https://github.com/danieljustus/symaira-appkit/compare/0.17.1...0.18.0
[0.17.1]: https://github.com/danieljustus/symaira-appkit/compare/0.17.0...0.17.1
[0.17.0]: https://github.com/danieljustus/symaira-appkit/compare/0.16.1...0.17.0
[0.16.1]: https://github.com/danieljustus/symaira-appkit/compare/0.16.0...0.16.1
[0.16.0]: https://github.com/danieljustus/symaira-appkit/compare/0.15.2...0.16.0
[0.15.2]: https://github.com/danieljustus/symaira-appkit/compare/0.15.1...0.15.2
[0.15.1]: https://github.com/danieljustus/symaira-appkit/compare/0.15.0...0.15.1
[0.15.0]: https://github.com/danieljustus/symaira-appkit/compare/0.14.2...0.15.0
[0.8.1]: https://github.com/danieljustus/symaira-appkit/compare/0.8.0...0.8.1
[0.8.0]: https://github.com/danieljustus/symaira-appkit/compare/0.7.0...0.8.0
[0.7.0]: https://github.com/danieljustus/symaira-appkit/compare/0.6.1...0.7.0
[0.6.1]: https://github.com/danieljustus/symaira-appkit/compare/0.6.0...0.6.1
[0.6.0]: https://github.com/danieljustus/symaira-appkit/compare/0.5.0...0.6.0
[0.2.3]: https://github.com/danieljustus/symaira-appkit/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/danieljustus/symaira-appkit/compare/v0.2.1...v0.2.2
[0.5.0]: https://github.com/danieljustus/symaira-appkit/compare/0.4.0...0.5.0
[0.4.0]: https://github.com/danieljustus/symaira-appkit/compare/0.3.0...0.4.0
[0.3.0]: https://github.com/danieljustus/symaira-appkit/compare/v0.2.1...0.3.0
[0.2.1]: https://github.com/danieljustus/symaira-appkit/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/danieljustus/symaira-appkit/compare/v0.1.2...v0.2.0
[0.1.2]: https://github.com/danieljustus/symaira-appkit/compare/v0.1.1...v0.1.2
[0.1.1]: https://github.com/danieljustus/symaira-appkit/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/danieljustus/symaira-appkit/releases/tag/v0.1.0
