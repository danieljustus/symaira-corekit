#!/usr/bin/env python3
"""Mechanical review of Swift sources against GUIDELINES.md.

Usage:
    python3 scripts/gui-review.py [--format text|json] [--fail-on error|warn] ROOT...
    python3 scripts/gui-review.py --self-test

Checks only what a regular expression can decide. The manual checklist in
GUIDELINES.md section 13 remains the reviewer's job. Output is grouped by file
in `path:line - RULE-ID severity message` form; project-level absences are
reported once under `## project`.

Point it at product sources. Scanning `Sources/SymairaTheme` itself is noise:
the library defines the raw colors and legacy aliases that products must not
use.

A finding that is correct for the screen but unavoidable is marked in the source,
on the finding's line or the line above, naming the rule and a reason:

    // gui-review: allow COLOR-1 board squares are fixed and do not follow the theme

An allow marker without a reason, or one naming a rule the tool does not report,
suppresses nothing and is itself a REVIEW-1 finding. Allowed findings stay
visible as `info`, so they do not fail `--fail-on error`.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

EXCLUDED_PARTS = {
    ".build",
    ".swiftpm",
    ".worktrees",
    ".app-test-build",
    "DerivedData",
    "Tests",
    "target-run",
    "docs",
}

# (rule, severity, pattern, message)
LINE_RULES = [
    ("COLOR-1", "error", r"Color\(hex:", "hex color; use a SymairaTokens role"),
    (
        "COLOR-1",
        "error",
        r"\b(foregroundStyle|foregroundColor|background|fill|tint|stroke|border)\("
        r"\s*(Color\.)?\.?(red|green|orange|yellow|blue|purple|pink|gray|white|black)\b",
        "raw system color; use SymairaTokens.ink/positive/warning/critical"
        " (a destructive button: .symairaButtonStyle(.destructive))",
    ),
    (
        "TYPE-1",
        "error",
        r"\.font\(\.system\(size",
        "fixed-size system font; use SymairaTypography or .symairaText(_:)",
    ),
    (
        "TYPE-1",
        "warn",
        r"\.font\(\.(largeTitle|title|title2|title3|headline|subheadline|body|callout|caption|caption2|footnote)\)",
        "system text style; use a SymairaTypography role (bundled Google Sans Flex/Figtree)",
    ),
    (
        "ICON-1",
        "warn",
        r"Image\(systemName:|systemImage:\s*\"",
        "SF Symbol string; use SymairaIcon (SymairaIconView, Label(_:symairaIcon:), icon: initializers)",
    ),

    (
        "ACTION-1",
        "warn",
        r"Button\(\s*\"(OK|Okay|Continue|Yes|No|Submit|Go|Proceed)\"",
        "vague button label; name the verb",
    ),
    (
        "MOTION-4",
        "error",
        r"\b(LinearGradient|RadialGradient|AngularGradient|EllipticalGradient)\(",
        "gradient on a surface; Liquid Topography uses flat roles",
    ),
    ("MOTION-4", "info", r"\.shadow\(", "shadow; allowed only on floating elements (menus, popovers, composer)"),
    (
        "MOTION-6",
        "warn",
        r"\b(SymairaBackdrop|BlueprintGrid|AmbientGlows)\b|\.glassCard\(|\.glassmorphicPanel\(|Color\.symaira[A-Z]",
        "legacy compatibility API; use the current Liquid Topography components",
    ),
    (
        "NATIVE-1",
        "warn",
        r"\b(SymairaFormSection|SymairaFilterMenu|SymairaIconButton|SymairaProgressStyle"
        r"|SymairaLoadingState|SymairaSheetScaffold|SymairaStatTile|SymairaSwitchToggleStyle)\b|\.symairaSwitch\b",
        "deprecated Symaira control; use the native control from the UI catalog (GUIDELINES NATIVE-1)",
    ),
    (
        "FORM-5",
        "warn",
        r"\.pickerStyle\(\s*\.segmented\s*\)",
        "bare segmented picker; use SymairaSegmentedControl (native picker with Symaira tint and one 36 pt height)",
    ),
    (
        "SHELL-1",
        "info",
        r"\bNavigationSplitView\b",
        "NavigationSplitView; on macOS use SymairaWorkspace (iOS keeps native split/tab views)",
    ),
    ("MOTION-1", "info", r"\bSymairaTopoView\(", "direct topography view; pass topography: to SymairaWorkspace"),
]

ICON_ONLY = re.compile(r"\.labelStyle\(\.iconOnly\)")
A11Y_LABEL = re.compile(r"accessibilityLabel")
ICON_ONLY_WINDOW = 6
BARE_PROGRESS = re.compile(r"ProgressView\(\)")
PROGRESS_LABEL = re.compile(r"accessibilityLabel|Text\(")
PROGRESS_WINDOW = 3
# Consume comments and complete single-line literals in source order so a
# closing quote cannot be paired with the opening quote of the next literal.
COPY_TOKENS = re.compile(r'//[^\n]*|/\*[\s\S]*?\*/|"((?:[^"\\\n]|\\.)*)"')
# FORM-2: the style owns the focus ring; a second .focused() on the same field
# competes with it. `.symaira(isFocused:)` and `.symaira(focus:)` are the
# supported spellings and are not matched here.
FIELD_STYLE = re.compile(r"\.textFieldStyle\(\s*\.symaira\s*\)")
FIELD_FOCUS = re.compile(r"\.focused\(")
# A `// gui-review: allow RULE[,RULE] reason` marker on the finding's line or the
# line above turns the finding into `info` and lists it separately.
ALLOW_MARKER = re.compile(r"//\s*gui-review:\s*allow\b(?P<tail>.*)$")
RULE_ID = re.compile(r"^[A-Z][A-Z0-9]*-[0-9]+$")

# (rule, severity, pattern, message) -- reported once when no file in the root matches
PROJECT_RULES = [
    ("KEY-1", "info", r"\.keyboardShortcut\(|\bSymairaCommands\s*\(", "no keyboard shortcuts in this source root"),
    ("SHELL-9", "info", r"\.commands\s*\{|CommandMenu\(|CommandGroup\(|\bSymairaCommands\s*\(", "no app menu commands"),
    ("POINTER-2", "info", r"\.contextMenu\b", "no context menus on rows or cards"),
    ("POINTER-3", "info", r"\.help\(", "no tooltips on icon-only controls"),
    ("SHELL-7", "info", r"\b(?:Settings|SymairaSettingsScene)\s*(?:\{|\(\s*(?:content\s*:)?\s*\{)", "no Settings scene (the gear and ⌘, need one)"),
]

SEVERITY_RANK = {"info": 0, "warn": 1, "error": 2}
COMPILED_LINE_RULES = [(r, s, re.compile(p), m) for r, s, p, m in LINE_RULES]
COMPILED_PROJECT_RULES = [(r, s, re.compile(p, re.MULTILINE), m) for r, s, p, m in PROJECT_RULES]
# Findings produced by the checks below that have no LINE_RULES entry.
INLINE_RULES = {"COPY-3", "ICON-2", "ICON-4", "FORM-2", "STATE-1"}
# Rule ids a `gui-review: allow` marker may name: everything this tool reports.
KNOWN_RULES = (
    {rule for rule, *_ in LINE_RULES}
    | {rule for rule, *_ in PROJECT_RULES}
    | INLINE_RULES
)


def swift_files(root: Path):
    if root.is_file():
        yield root
        return
    for path in sorted(root.rglob("*.swift")):
        if EXCLUDED_PARTS.isdisjoint(path.relative_to(root).parts):
            yield path


def menu_label_icons(text: str):
    # Mask ordinary Swift strings and comments, retaining offsets and newlines.
    masked = re.sub(
        r'//[^\n]*|/\*[\s\S]*?\*/|"(?:\\.|[^"\\])*"',
        lambda m: re.sub(r'[^\n]', ' ', m.group()), text,
    )

    def closing_brace(start):
        depth = 0
        for pos in range(start, len(masked)):
            if masked[pos] == '{':
                depth += 1
            elif masked[pos] == '}':
                depth -= 1
                if depth == 0:
                    return pos
        return None

    for menu in re.finditer(r'\bMenu\s*\{', masked):
        end = closing_brace(menu.end() - 1)
        if end is None:
            continue
        label = re.match(r'\s*label\s*:\s*\{', masked[end + 1:])
        if not label:
            continue
        start = end + label.end()
        end_label = closing_brace(start)
        if end_label is None:
            continue
        for icon in re.finditer(r'\bSymairaIconView\s*\(', masked[start + 1:end_label]):
            yield start + 1 + icon.start()


def field_focus_conflicts(lines: list[str]):
    """Yield the 1-based line of each `.symaira` field that also carries `.focused(`.

    The chain is the line with the style plus its continuation lines (each starts
    with `.`) and, when the style line is itself a continuation, its head line.
    A `.focused()` anywhere in that statement competes with the style's own
    focus binding (FORM-2).
    """
    for index, line in enumerate(lines):
        if not FIELD_STYLE.search(line):
            continue
        start = index
        while start > 0 and lines[start - 1].lstrip().startswith("."):
            start -= 1
        if start < index:
            start -= 1
        end = index
        while end + 1 < len(lines) and lines[end + 1].lstrip().startswith("."):
            end += 1
        if any(FIELD_FOCUS.search(lines[i]) for i in range(max(start, 0), end + 1)):
            yield index + 1


def allow_markers(lines: list[str], display: str):
    """Return (allowed by line, marker findings).

    `allowed` maps a finding line to the (rule ids, reason) a marker permits; a
    marker covers its own line and the line below. An unusable marker (no rule
    id, an unknown rule id, no reason) permits nothing and is reported as
    REVIEW-1 so it cannot hide a finding by accident.
    """
    allowed: dict[int, tuple[set[str], str]] = {}
    problems: list[dict] = []
    for index, line in enumerate(lines, start=1):
        match = ALLOW_MARKER.search(line)
        if not match:
            continue
        tail = match.group("tail").strip()
        head, _, rest = tail.partition(" ")
        rules = [part.strip() for part in head.split(",") if part.strip()]
        reason = rest.strip()
        unknown = [rule for rule in rules if rule not in KNOWN_RULES]
        message = None
        if not rules:
            message = "gui-review: allow marker names no rule"
        elif unknown:
            message = f"gui-review: allow marker names an unknown rule ({', '.join(unknown)})"
        elif not reason:
            message = "gui-review: allow marker without a reason (say why the rule is acceptable)"
        if message:
            problems.append({"file": display, "line": index, "rule": "REVIEW-1",
                             "severity": "warn", "message": message})
            continue
        for target in (index, index + 1):
            known, earlier = allowed.get(target, (set(), reason))
            allowed[target] = (known | set(rules), earlier or reason)
    return allowed, problems


def review_text(text: str, display: str) -> list[dict]:
    findings = [
        {"file": display, "line": text.count("\n", 0, pos) + 1, "rule": "ICON-4", "severity": "warn",
         "message": "Menu label uses SymairaIconView; use Image(symairaIcon:)"}
        for pos in menu_label_icons(text)
    ]
    copy_lines = {
        text.count("\n", 0, match.start()) + 1
        for match in COPY_TOKENS.finditer(text)
        if match[1] is not None and "..." in match[1]
    }
    lines = text.splitlines()
    for index, line in enumerate(lines, start=1):
        stripped = line.lstrip()
        if stripped.startswith("//") or stripped.startswith("import "):
            continue
        if index in copy_lines:
            findings.append({"file": display, "line": index, "rule": "COPY-3", "severity": "warn",
                             "message": "three dots; use the ellipsis character …"})
        for rule, severity, pattern, message in COMPILED_LINE_RULES:
            if pattern.search(line):
                findings.append({"file": display, "line": index, "rule": rule, "severity": severity, "message": message})
        if BARE_PROGRESS.search(line):
            # Include the matching line: a same-line .accessibilityLabel labels the spinner.
            following = lines[index - 1 : index + PROGRESS_WINDOW]
            if not any(PROGRESS_LABEL.search(l) for l in following):
                findings.append(
                    {
                        "file": display,
                        "line": index,
                        "rule": "STATE-1",
                        "severity": "warn",
                        "message": 'bare ProgressView(); use ProgressView("Loading <noun>…") or add a label',
                    }
                )
        if ICON_ONLY.search(line):
            lo = max(0, index - 1 - ICON_ONLY_WINDOW)
            hi = min(len(lines), index + ICON_ONLY_WINDOW)
            if not any(A11Y_LABEL.search(l) for l in lines[lo:hi]):
                findings.append(
                    {
                        "file": display,
                        "line": index,
                        "rule": "ICON-2",
                        "severity": "warn",
                        "message": "icon-only label without accessibilityLabel nearby",
                    }
                )
    findings.extend(
        {
            "file": display,
            "line": line,
            "rule": "FORM-2",
            "severity": "warn",
            "message": "textFieldStyle(.symaira) and .focused() on the same field; the style owns the ring — "
            "use .symaira(isFocused: focus == .field) or .symaira(focus:)",
        }
        for line in field_focus_conflicts(lines)
    )
    allowed, marker_findings = allow_markers(lines, display)
    findings.extend(marker_findings)
    for finding in findings:
        permit = allowed.get(finding["line"])
        if permit and finding["rule"] in permit[0]:
            finding["severity"] = "info"
            finding["allowed"] = True
            finding["reason"] = permit[1]
    return findings


def review_roots(roots: list[Path]) -> tuple[list[dict], list[dict], int]:
    findings: list[dict] = []
    corpus: list[str] = []
    scanned = 0
    for root in roots:
        base = root if root.is_dir() else root.parent
        for path in swift_files(root):
            text = path.read_text(encoding="utf-8", errors="replace")
            scanned += 1
            corpus.append(text)
            findings.extend(review_text(text, path.relative_to(base).as_posix() if path != root else path.name))
    joined = "\n".join(corpus)
    project = [
        {"file": "project", "line": 0, "rule": rule, "severity": severity, "message": message}
        for rule, severity, pattern, message in COMPILED_PROJECT_RULES
        if scanned and not pattern.search(joined)
    ]
    return findings, project, scanned


def render_text(findings: list[dict], project: list[dict], scanned: int) -> str:
    out: list[str] = []
    allowed = [item for item in findings if item.get("allowed")]
    by_file: dict[str, list[dict]] = {}
    for item in findings:
        if item.get("allowed"):
            continue
        by_file.setdefault(item["file"], []).append(item)
    for file in sorted(by_file):
        out.append(f"## {file}")
        for item in sorted(by_file[file], key=lambda i: (i["line"], i["rule"])):
            out.append(f"{file}:{item['line']} - {item['rule']} {item['severity']} {item['message']}")
        out.append("")
    if allowed:
        # Still clickable and still visible: an allow marker lowers severity, it
        # does not hide the finding.
        out.append("## allowed")
        for item in sorted(allowed, key=lambda i: (i["file"], i["line"], i["rule"])):
            out.append(
                f"{item['file']}:{item['line']} - {item['rule']} info {item['message']}"
                f" — allowed: {item['reason']}"
            )
        out.append("")
    if project:
        out.append("## project")
        for item in project:
            out.append(f"project - {item['rule']} {item['severity']} {item['message']}")
        out.append("")
    counts = {level: 0 for level in SEVERITY_RANK}
    for item in findings + project:
        counts[item["severity"]] += 1
    allowed_note = f", {len(allowed)} allowed" if allowed else ""
    out.append(
        f"{scanned} Swift files scanned, {len(by_file)} with findings: "
        f"{counts['error']} error, {counts['warn']} warn, {counts['info']} info{allowed_note}"
    )
    return "\n".join(out)


def self_test() -> int:
    fixture = """
import SwiftUI
// Image(systemName: "comment") must be ignored
struct Fixture: View {
    var body: some View {
        Text("Hi").foregroundStyle(.red)
        Text("Loading...")
        Image(systemName: "gear")
        Text("x").font(.system(size: 12))
        Text("y").font(.headline)
        ProgressView()
        Button("OK") {}
        Rectangle().fill(LinearGradient(colors: [], startPoint: .top, endPoint: .bottom))
        Label("Settings", systemImage: "gearshape").labelStyle(.iconOnly)
        SymairaBadge("ok", tone: .positive, systemImage: "checkmark")
        Text("fine").symairaText(.body).foregroundStyle(SymairaTokens.ink)
        ProgressView("Loading jobs…")
        Form { Toggle("Sync", isOn: $sync).toggleStyle(.switch).tint(SymairaTokens.selected) }
        SymairaFilterMenu("Mode", selection: $mode, options: options)
        Picker("Mode", selection: $mode) { Text("A").tag(0) }.pickerStyle(.segmented)
        SymairaSegmentedControl("Mode", selection: $mode, options: options)
        Button("Delete Request", role: .destructive) {}.symairaButtonStyle(.destructive)
        Button("Delete Request", role: .destructive) {}.buttonStyle(.borderedProminent).tint(.red)
    }
}
"""
    found = review_text(fixture, "fixture.swift")
    expected = {
        "COLOR-1", "COPY-3", "ICON-1", "TYPE-1", "STATE-1", "ACTION-1", "MOTION-4", "ICON-2", "NATIVE-1", "FORM-5",
    }
    got = {item["rule"] for item in found}
    clean_lines = {16, 17, 18, 21, 22}
    destructive_red = [item for item in found if item["line"] == 23 and item["rule"] == "COLOR-1"]
    leaked = [item for item in found if item["line"] in clean_lines]
    comment_hits = [item for item in found if item["line"] == 3]
    project = [
        rule
        for rule, _, pattern, _ in COMPILED_PROJECT_RULES
        if not pattern.search(fixture)
    ]
    problems = []
    if got != expected:
        problems.append(f"rules: expected {sorted(expected)}, got {sorted(got)}")
    if leaked:
        problems.append(f"clean lines flagged: {leaked}")
    if comment_hits:
        problems.append(f"comment line flagged: {comment_hits}")
    if not destructive_red:
        problems.append("tint(.red) on a destructive button not flagged as COLOR-1")
    same_line = 'ProgressView().controlSize(.small).accessibilityLabel(String(localized: "Syncing…"))\n}\n'
    if any(item["rule"] == "STATE-1" for item in review_text(same_line, "same-line.swift")):
        problems.append("same-line labelled ProgressView() flagged as STATE-1")
    if set(project) != {r for r, _, _, _ in PROJECT_RULES}:
        problems.append(f"project rules: {project}")
    shell_rules = {"KEY-1", "SHELL-7", "SHELL-9"}
    shell_cases = [
        ("", shell_rules),
        ("SymairaSettingsButton()", shell_rules),
        ("SymairaCommands(destinations: destinations, selection: $selection)", {"SHELL-7"}),
        ("SymairaSettingsScene { ProductSettings() }", {"KEY-1", "SHELL-9"}),
        ("SymairaSettingsScene(content: { ProductSettings() })", {"KEY-1", "SHELL-9"}),
        ("SymairaCommands(destinations: [], selection: $selection)\nSymairaSettingsScene { Text(\"Settings\") }", set()),
        ('.commands { CommandMenu("Navigate") { Button("Overview") {}.keyboardShortcut("1") } }\nSettings { Text("Settings") }', set()),
        ("let SymairaCommandsPreview = 1\nlet SymairaSettingsScenePreview = 1", shell_rules),
    ]
    for source, expected_absences in shell_cases:
        absences = {
            rule for rule, _, pattern, _ in COMPILED_PROJECT_RULES
            if rule in shell_rules and not pattern.search(source)
        }
        if absences != expected_absences:
            problems.append(f"shell fixture {source!r}: expected {sorted(expected_absences)}, got {sorted(absences)}")
    menu_cases = [
        ('Menu { Button("Go") {} } label: { SymairaIconView(.more) }', 1),
        ('Menu { SymairaIconView(.more) } label: { Image(symairaIcon: .more) }', 0),
        ('Menu { Button("}") {} } label: { HStack { SymairaIconView(.more) } }', 1),
        ('// Menu {} label: { SymairaIconView(.more) }\nButton {} label: { SymairaIconView(.more) }', 0),
        ('Menu {} label: { /* SymairaIconView(.more) */ Image(symairaIcon: .more) }', 0),
    ]
    for source, expected_count in menu_cases:
        hits = [f for f in review_text(source, "menu.swift") if f["rule"] == "ICON-4"]
        if len(hits) != expected_count:
            problems.append(f"menu fixture {source!r}: expected {expected_count}, got {len(hits)}")
    copy_cases = [
        ('TextField("Description", text: $description).lineLimit(2...6).accessibilityIdentifier("description")', 0),
        ('Text("Loading...")', 1),
        ('Text("Loading…")', 0),
        (r'Text("Loading \"campaigns\"...")', 1),
        ('Text("Loading…") // Previously "Loading..."', 0),
    ]
    for source, expected_count in copy_cases:
        hits = [f for f in review_text(source, "copy.swift") if f["rule"] == "COPY-3"]
        if len(hits) != expected_count:
            problems.append(f"copy fixture {source!r}: expected {expected_count}, got {len(hits)}")
    allow_cases = [
        # (source, rule ids that must stay reported, rule ids that must be allowed)
        ("Color(hex: 0xEBECD0) // gui-review: allow COLOR-1 board squares are fixed", [], ["COLOR-1"]),
        ("// gui-review: allow COLOR-1 board squares are fixed\nColor(hex: 0xEBECD0)", [], ["COLOR-1"]),
        (
            'Color(hex: 0xEBECD0) // gui-review: allow COLOR-1,TYPE-1 board content\n'
            'Text("x").font(.system(size: 12))',
            [],
            ["COLOR-1", "TYPE-1"],
        ),
        ("Color(hex: 0xEBECD0) // gui-review: allow COLOR-1", ["COLOR-1", "REVIEW-1"], []),
        ("Color(hex: 0xEBECD0) // gui-review: allow TYPE-1 board squares are fixed", ["COLOR-1"], []),
        ("Color(hex: 0xEBECD0) // gui-review: allow board squares are fixed", ["COLOR-1", "REVIEW-1"], []),
        ("// gui-review: allow COLOR-1 one line too far\n\nColor(hex: 0xEBECD0)", ["COLOR-1"], []),
    ]
    for source, reported_rules, allowed_rules in allow_cases:
        case_findings = review_text(source, "allow.swift")
        reported = sorted(f["rule"] for f in case_findings if not f.get("allowed"))
        allowed_found = sorted(f["rule"] for f in case_findings if f.get("allowed"))
        if reported != sorted(reported_rules) or allowed_found != sorted(allowed_rules):
            problems.append(
                f"allow fixture {source!r}: expected reported {sorted(reported_rules)} /"
                f" allowed {sorted(allowed_rules)}, got {reported} / {allowed_found}"
            )
    allowed_severities = {
        f["severity"] for f in review_text(allow_cases[0][0], "allow.swift") if f.get("allowed")
    }
    if allowed_severities != {"info"}:
        problems.append(f"allowed findings must be info (a 0-error gate ignores them), got {allowed_severities}")
    field_cases = [
        ('TextField("Endpoint", text: $endpoint).textFieldStyle(.symaira).focused($focus, equals: .endpoint)', 1),
        (
            'TextField("Endpoint", text: $endpoint)\n'
            "    .focused($focus, equals: .endpoint)\n"
            "    .textFieldStyle(.symaira)",
            1,
        ),
        (
            'TextField("Endpoint", text: $endpoint)\n'
            "    .textFieldStyle(.symaira)\n"
            "    .focused($focus, equals: .endpoint)",
            1,
        ),
        (
            'TextField("Endpoint", text: $endpoint)\n'
            "    .accessibilityIdentifier(\"endpoint\")\n"
            "    .textFieldStyle(.symaira)",
            0,
        ),
        (
            'TextField("Endpoint", text: $endpoint).textFieldStyle(.symaira(isFocused: focus == .endpoint))'
            ".focused($focus, equals: .endpoint)",
            0,
        ),
        ('TextField("Endpoint", text: $endpoint).textFieldStyle(.symaira(focus: $endpointFocused))', 0),
        (
            'TextField("Name", text: $name).textFieldStyle(.symaira)\n'
            'TextField("Host", text: $host).focused($focus, equals: .host)',
            0,
        ),
    ]
    for source, expected_count in field_cases:
        hits = [f for f in review_text(source, "field.swift") if f["rule"] == "FORM-2"]
        if len(hits) != expected_count:
            problems.append(f"field fixture {source!r}: expected {expected_count}, got {len(hits)}")
    if problems:
        print("self-test FAILED\n" + "\n".join(problems))
        return 1
    print(
        f"self-test passed: {len(found)} findings on the fixture, {len(project)} project-level absences,"
        f" {len(allow_cases)} allow-marker and {len(field_cases)} text-field focus cases"
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("roots", nargs="*", type=Path, help="Swift source roots or files")
    parser.add_argument("--format", choices=("text", "json"), default="text")
    parser.add_argument("--fail-on", choices=("error", "warn"), help="exit 1 when a finding of this severity or higher exists")
    parser.add_argument("--self-test", action="store_true", help="run the built-in fixture check and exit")
    args = parser.parse_args()

    if args.self_test:
        return self_test()
    if not args.roots:
        parser.error("at least one ROOT is required (or --self-test)")
    missing = [str(r) for r in args.roots if not r.exists()]
    if missing:
        parser.error(f"not found: {', '.join(missing)}")

    findings, project, scanned = review_roots(args.roots)
    if args.format == "json":
        print(json.dumps({"scanned": scanned, "findings": findings, "project": project}, indent=2, ensure_ascii=False))
    else:
        print(render_text(findings, project, scanned))

    if args.fail_on:
        threshold = SEVERITY_RANK[args.fail_on]
        if any(SEVERITY_RANK[item["severity"]] >= threshold for item in findings + project):
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
