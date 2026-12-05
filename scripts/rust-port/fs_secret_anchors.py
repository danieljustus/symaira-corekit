"""Reviewed SHA-256 anchors for native FS/SEC frozen-v1 captures.

Re-registered on 2026-12-05 for darwin-arm64 and linux-amd64 after the new
symaira-core-cli workspace member changed the root Cargo.toml and the lockfile
dependency closure, and golang.org/x/mod moved to v0.40.0 in the Go oracle
helper's go.mod and go.sum. All are bound inputs. The Go observations of every
new capture are byte-identical to the 2026-12-02 registration; only the
candidate and module records, commit heads, go env outputs, the rebuilt probe
binary and per-run identities differ.
windows-amd64 is retained unchanged as historical evidence: Windows left the
supported platform scope (#459) and no gate replays it. Capture never edits
this map; replay has no historical fallback.
See docs/rust-port/evidence/frozen-reregistration-20261205.json (previous: docs/rust-port/evidence/frozen-reregistration-20261202.json).
"""

TRUSTED_CAPTURE_SHA256: dict[str, str] = {
    'darwin-arm64': 'b4ba4c2e21b3b40bf09bc8a45f7e00e03890d1e688ab0198fa82e0d3b15f59d3',
    'linux-amd64': 'b585c1726dd424bde67848eebc25ca63278643c4178fc869d22a0396fc209127',
    'windows-amd64': '9cd98c130b84fba3eec1e5817fa9c9ba3b51b735145dbe324932decf9a1e4565'
}
