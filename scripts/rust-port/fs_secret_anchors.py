"""Reviewed SHA-256 anchors for native FS/SEC frozen-v1 captures.

Re-registered on 2026-12-08 for darwin-arm64 and linux-amd64 after the
serde_json 1.0.157 requirement (RUSTSEC-2026-0649, -0650, -0659) changed the
root Cargo.toml and the lockfile dependency closure. Both are bound inputs.
The Go observations of every new capture are byte-identical to the 2026-12-05
registration; only the candidate records, commit heads, go env outputs, the
per-run helper module records, the rebuilt probe binary and per-run
identities differ.
windows-amd64 is retained unchanged as historical evidence: Windows left the
supported platform scope (#459) and no gate replays it. Capture never edits
this map; replay has no historical fallback.
See docs/rust-port/evidence/frozen-reregistration-20261208.json (previous: docs/rust-port/evidence/frozen-reregistration-20261205.json).
"""

TRUSTED_CAPTURE_SHA256: dict[str, str] = {
    'darwin-arm64': 'f3516539a95d66b4bb5b370501a9ad116c8e0ce30fdd8029c3d6c1b3250efb3e',
    'linux-amd64': '2298ec8a91a605b4e621296f0450a1254e737a5ecc784d5a5e3d2293f509c6cb',
    'windows-amd64': '9cd98c130b84fba3eec1e5817fa9c9ba3b51b735145dbe324932decf9a1e4565'
}
