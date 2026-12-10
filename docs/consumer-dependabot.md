# Consumer Dependabot setup

A CoreKit release reaches every consumer through Dependabot. This page is the
setup each consumer repository carries; [ADR 0002](adr/0002-rust-distribution-git-pins.md)
(amendment 2026-11-16) explains why the pins look the way they do.

## What lands a release

1. **Pins Dependabot can move.** Cargo: `tag = "vX.Y.Z"`, never `rev` or
   `branch`. Swift: `exact: "X.Y.Z"` in `Package.swift`, `exactVersion` in an
   XcodeGen `project.yml`. Dependabot reads Swift pins only from a tracked
   `Package.swift` or a tracked `*.xcodeproj`; a `project.yml` whose Xcode
   project is git-ignored is invisible to it.
2. **`dependabot.yml`** groups the CoreKit pins per ecosystem, checks daily and
   exempts them from the cooldown (template below).
3. **`.github/workflows/corekit-dependabot.yml`** calls the composite action
   [`.github/actions/dependabot-corekit`](../.github/actions/dependabot-corekit/action.yml).
   For a pull request that bumps only CoreKit it copies the new version into
   the files Dependabot never edits (`project.yml`, a
   `[workspace.dependencies]` tag in `Cargo.toml` with every `Cargo.lock`
   re-resolved, including a second workspace such as `fuzz/`, a root `Package.swift` and
   its `Package.resolved` behind a local `.package(path:)` package that pins
   CoreKit too), pushes that commit with a
   write deploy key of the repository and enables auto-merge. A push made with
   `GITHUB_TOKEN` starts no workflow; the deploy-key push makes the pull
   request's own CI run on the synced commit. The repository's required status
   checks decide the merge; any other dependency update is left for review.
   GitHub performs the auto-merge as the actor that enabled it. With the
   default `GITHUB_TOKEN` that merge starts no workflow either, so the default
   branch head carries no push CI run until the next human push, and gates
   that read the head's check runs (release workflows, audits) see none. Pass
   a GitHub App installation token as `github-token` to avoid that (see
   [Push CI after the merge](#push-ci-after-the-merge)); the action warns
   while it runs with `GITHUB_TOKEN`.
4. **Deploy key** `corekit-dependabot-sync` (write access, this repository
   only) whose private half is the Dependabot secret
   `COREKIT_SYNC_DEPLOY_KEY`. Workflows started by Dependabot read only
   Dependabot secrets.

`corekit_pins.py` (next to the action) is also the consumer's local check:
`python3 -I corekit_pins.py` fails on drift or a non-tag Cargo pin, `--fix`
repairs the drift.

## Private repositories

GitHub Free offers no required status checks or auto-merge for private
repositories, so step 3 cannot gate a merge there. Private consumers keep
steps 1 and 2; a scheduled job on the maintainer's Mac checks out each open
CoreKit pull request, runs `corekit_pins.py --fix`, builds and tests the app
and merges only on success. It also bumps a `project.yml` whose Xcode project
is git-ignored, which Dependabot cannot see.

## Templates

`dependabot.yml` entries (keep the directories that hold a CoreKit pin):

```yaml
  - package-ecosystem: "cargo"
    directory: "/"
    schedule:
      interval: "daily"
    cooldown:
      exclude: ["symaira-core-*"]
    groups:
      symaira-corekit:
        patterns: ["symaira-core-*"]
      # Any broader cargo group must exclude the CoreKit crates, or it wins
      # and Dependabot drops their Git tag bump.

  - package-ecosystem: "swift"
    directories: ["/", "/app"]
    schedule:
      interval: "daily"
    cooldown:
      exclude: ["*symaira-corekit*"]
    groups:
      symaira-corekit:
        patterns: ["*symaira-corekit*"]

  - package-ecosystem: "github-actions"
    directory: "/"
    schedule:
      interval: "weekly"
    groups:
      symaira-corekit:
        patterns: ["danieljustus/symaira-corekit*"]
```

`.github/workflows/corekit-dependabot.yml` (public repositories):

```yaml
name: CoreKit Dependabot
on:
  pull_request:
    branches: [main]
permissions:
  contents: write
  pull-requests: write
  actions: write
jobs:
  corekit:
    # The sync commit's own run is started by the deploy-key owner, gets no
    # Dependabot secrets and has nothing left to do, so skip it.
    if: github.event.pull_request.user.login == 'dependabot[bot]' && github.actor == 'dependabot[bot]' # zizmor: ignore[bot-conditions] only narrows the author check
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: danieljustus/symaira-corekit/.github/actions/dependabot-corekit@<full-sha> # vX.Y.Z
        with:
          ssh-key: ${{ secrets.COREKIT_SYNC_DEPLOY_KEY }}
```

Deploy key and secret, from a maintainer shell (the private key never leaves
the pipe and the temporary directory):

```sh
repo=danieljustus/<consumer>; d="$(mktemp -d)"
ssh-keygen -q -t ed25519 -N '' -C corekit-dependabot-sync -f "$d/k"
gh api "repos/$repo/keys" -f title=corekit-dependabot-sync -f key="$(cat "$d/k.pub")" -F read_only=false
gh secret set COREKIT_SYNC_DEPLOY_KEY --app dependabot -R "$repo" <"$d/k"
rm -rf "$d"
```

The repository needs "Allow auto-merge" enabled and a ruleset or branch
protection with required status checks; without one, `gh pr merge --auto`
merges at once.

### Push CI after the merge

A merge performed for a GitHub App starts the default branch's `push`
workflows; one performed for `GITHUB_TOKEN` does not. Once per owner, create a
GitHub App with repository permissions Contents, Pull requests, Actions and
Workflows, each read and write (Workflows because the updates of the action pin
itself edit `.github/workflows`), install it only on the consumer repositories,
and store its client ID and private key as the Dependabot secrets
`COREKIT_APP_CLIENT_ID` and `COREKIT_APP_PRIVATE_KEY`. The job then mints a
short-lived installation token for this repository, limited to those four
permissions, and passes it on:

```yaml
    steps:
      - id: app-token
        uses: actions/create-github-app-token@f418cff399f7aef4c2f0ad47e25ca7a6abbdd6fc # v3.4.0
        with:
          client-id: ${{ secrets.COREKIT_APP_CLIENT_ID }}
          private-key: ${{ secrets.COREKIT_APP_PRIVATE_KEY }}
          permission-contents: write
          permission-pull-requests: write
          permission-actions: write
          permission-workflows: write
      - uses: danieljustus/symaira-corekit/.github/actions/dependabot-corekit@<full-sha> # vX.Y.Z
        with:
          github-token: ${{ steps.app-token.outputs.token }}
          ssh-key: ${{ secrets.COREKIT_SYNC_DEPLOY_KEY }}
```

Without the `permission-*` inputs the token inherits every permission of the
installation (zizmor `github-app`). Without the App the action keeps working;
only the push CI run on the merged head is missing.
