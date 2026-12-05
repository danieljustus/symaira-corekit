# ADR 0003: Pin native macOS CI to the supported ARM64 compatibility runner

Status: accepted, 2026-10-03.

## Decision

Run the macOS lanes on GitHub's `macos-15` ARM64 runner. Verify `uname -m` is
`arm64` and print `sw_vers` in every native macOS job. Keep Linux and Windows,
all contract case counts, mutation controls, strict byte/source binding,
security/Miri, API and real signed-release acceptance gates.

Existing check contexts such as `test (macos-26)` retain their historical names
for branch-protection compatibility. The matrix value is a **legacy check
context**, not a statement of the executing macOS version. `runs-on`, the
recorded runner identity and job logs identify the actual supported runner.
Artifact names may retain that same context; no historical observation or
provenance record is relabeled as a new capture.

## Reasoning

Required macOS-26 jobs remained queued for more than seven hours while their
Linux/Windows peers completed. GitHub's public status reported Actions
operational, so there is no evidence to blame a general outage. The supported
[runner image catalog](https://github.com/actions/runner-images) lists both
`macos-15` and `macos-26` as ARM64; `macos-15-intel` is a different architecture.
Pinning the older supported native runtime also tests compatibility below the
newest operating system and avoids a moving `macos-latest` alias.

This changes runner selection, not acceptance. Genuine Darwin/ARM64 frozen Go
captures keep their original bytes and capture identity. Actual Rust still
replays their observations natively, and source-bound reports remain required.
Never count queued, skipped, zero-case or cross-compiled runs as native proof.
A runner selection cannot prove another OS version has been tested.

## Maintenance

Move to a newer supported runner before macOS 15 is retired, after exact-source
native contract and security acceptance there. A future check-name cleanup
must migrate protected required contexts atomically with repository settings;
until then preserving their names avoids removing an enforced gate. Do not
disable branch protection or merge through failing required checks.

For transient infrastructure failures, permit one bounded rerun on the same
source only after examining its actual error. An observed Linux `ETXTBSY` when
starting a freshly written test fixture is such a candidate; reproducible
failure requires a fix. A rerun does not replace a passing test or alter its
assertions, inputs or process-cleanup requirements.

## Amendment 2026-12-05: one macOS runner for the CI workflow (#534)

GitHub Free runs at most five hosted macOS jobs at a time across the whole
account. The CI workflow started nine macOS jobs per push (one per native
lane), the frozen workflows two more, so a single push exceeded the limit and
waited behind every other repository's macOS work; GitHub also cancelled jobs
with "The job was not acquired by Runner of type hosted even after multiple
attempts".

`ci.yml` now runs every native macOS lane as sequential steps of one
`native-macos` job on `macos-15`. Each step runs the commands of its Linux job
and uses `!cancelled()`, so one run reports every failing lane. The per-lane
jobs keep their `(ubuntu-latest)` legs and names. The protected
`test (macos-26)` context is now a small Ubuntu job that passes only when
`native-macos` succeeded; a never-acquired runner leaves `native-macos`
cancelled and the context failing, and the fail-closed merge gate treats both
jobs as unconditional. The macOS lanes check out the pull request head, as the
source-bound lanes already did. Artifact names keep the `macos-26` context.
With the two frozen workflows a push now starts three hosted macOS jobs.

## Linux executable fixture publication

The unchanged `verifier_process_success_and_failure_are_not_confused` test
failed with `ETXTBSY` in two different native Linux jobs, including run
`37139913445`, job `111252961736`. This repeated failure needs a fixture repair.
The private synchronous verifier now accepts a preconstructed command; production
still constructs the same installed Cosign executable with the same arguments.
The Unix test interprets its private, non-executable script with `/bin/sh`, so it
reads the newly written file instead of executing that inode. Its exact argument,
input-byte and failure checks remain active, with an additional actual wrong-byte
rejection. No production retry, security assertion removal or passing result is
substituted for a failed execution. The signed-release and native process-tree
gates continue to execute their real commands.
