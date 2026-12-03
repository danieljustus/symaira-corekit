"""Reviewed SHA-256 anchors for native FS/SEC frozen-v1 captures.

Re-registered on 2026-12-02 for darwin-arm64 and linux-amd64 after
rust-toolchain.toml moved to 1.100.1 and the Unix-only nix dependency of
symaira-core-fs moved to 0.32.0, which also changes the lockfile dependency
closure. Both are bound inputs. The Go observations, raw observations, case
inventory and oracle of every new capture are byte-identical to the earlier
2026-11-26 registration; only the candidate source and lockfile-closure
records, commit heads, Go toolchain and module identities, the rebuilt probe
binary and per-run identities differ.
windows-amd64 is retained unchanged as historical evidence: Windows left the
supported platform scope (#459) and no gate replays it. Capture never edits
this map; replay has no historical fallback.
See docs/rust-port/evidence/frozen-reregistration-20261202.json (previous: docs/rust-port/evidence/frozen-reregistration-20261126-windows.json).
"""

TRUSTED_CAPTURE_SHA256: dict[str, str] = {
    'darwin-arm64': 'a16deca154fa0873e25ce186f3323dcb5d0936b70b1efc47e4f0b43c255e9ef4',
    'linux-amd64': '38aeca76a1c460cac4914b18a95d3aa2693c5581430d14a6cac66fe106deb90f',
    'windows-amd64': '9cd98c130b84fba3eec1e5817fa9c9ba3b51b735145dbe324932decf9a1e4565'
}
