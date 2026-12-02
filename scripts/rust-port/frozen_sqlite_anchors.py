"""Reviewed native SQLite reports; capture never changes this map.

Re-registered on 2026-12-02 for darwin-arm64 and linux-amd64 from pull-request
CI run 46881338359 (source commit 8e098ae57a6ae0d0552ef3c0ebb9b10041a43b4c,
candidate revision d5e45f73e904d413ee7044221479b72c7c4e06ec) after
rust-toolchain.toml moved to 1.100.1 and symaira-core-fs moved to nix 0.32.0,
which changes the lockfile dependency closure, and after test_acceptance.py
pointed at the new acceptance capture. Typed verdicts, checked fields and
accepted differences are unchanged; Go observations differ only in capture
timestamps and the test_acceptance.py harness hash. windows-amd64 is retained
unchanged as historical evidence: Windows left the supported platform scope
(#459) and no gate replays it.
See docs/rust-port/evidence/frozen-reregistration-20261202.json (previous: docs/rust-port/evidence/frozen-reregistration-20261126-windows.json).
"""

CAPTURES = {'darwin-arm64': {'artifact_id': 15606654464,
                  'manifest': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-candidate-source.json',
                  'manifest_sha256': '54535e03d856dfa5597069022d02e747b7e276e4b38c7edc1dde10a549ff424b',
                  'report': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-report.json',
                  'report_sha256': '2eeb5618fa0d0aa87da8312a9ecfa8e769edec0ef9d551c576af0c3a1bfc33aa',
                  'source_commit': '8e098ae57a6ae0d0552ef3c0ebb9b10041a43b4c',
                  'workflow_run': 46881338359},
 'linux-amd64': {'artifact_id': 15601659520,
                 'manifest': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-candidate-source.json',
                 'manifest_sha256': '54535e03d856dfa5597069022d02e747b7e276e4b38c7edc1dde10a549ff424b',
                 'report': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-report.json',
                 'report_sha256': '3c17f825c66d0edb8c3567e98569e756c299a6d6dd60079ea0cdf0e3a336d0a6',
                 'source_commit': '8e098ae57a6ae0d0552ef3c0ebb9b10041a43b4c',
                 'workflow_run': 46881338359},
 'windows-amd64': {'artifact_id': 12328925122,
                   'manifest': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-candidate-source.json',
                   'manifest_sha256': '9d5f9e4fc3e96b96efa811dd91edff161528c9efed59f5a88592d2eb9a799896',
                   'report': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-report.json',
                   'report_sha256': '23d0e2145549e67e74731aef64f747ec431b1e7fc1a7386691b2a25e5698e61f',
                   'source_commit': '71e3c280e51c76afb45ba46d972cd0dc8bb3d44e',
                   'workflow_run': 39560151712}}
