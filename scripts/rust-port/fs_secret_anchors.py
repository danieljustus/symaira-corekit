"""Reviewed SHA-256 anchors for native FS/SEC frozen-v1 captures.

Re-registered on 2026-12-09 for darwin-arm64 and linux-amd64 after the serde
1.0.230 requirement (1.0.229 was yanked) changed the root Cargo.toml and the
lockfile dependency closure. Both are bound inputs.
The Go observations of every new capture are byte-identical to the 2026-12-08
registration; only the candidate records, commit heads, go env outputs, the
per-run helper module records, the rebuilt probe binary and per-run
identities differ.
windows-amd64 is retained unchanged as historical evidence: Windows left the
supported platform scope (#459) and no gate replays it. Capture never edits
this map; replay has no historical fallback.
See docs/rust-port/evidence/frozen-reregistration-20261209.json (previous: docs/rust-port/evidence/frozen-reregistration-20261208.json).
"""

TRUSTED_CAPTURE_SHA256: dict[str, str] = {
    'darwin-arm64': 'dd9abad826e3e095d8b5b89e8cad398c4290ab147526c4f12e7e1d4f092a508a',
    'linux-amd64': '2d0db7315ee7619f73e6bd2983c329ebbaeebf3839bf5c4c68d81f572a28fbb9',
    'windows-amd64': '9cd98c130b84fba3eec1e5817fa9c9ba3b51b735145dbe324932decf9a1e4565'
}
