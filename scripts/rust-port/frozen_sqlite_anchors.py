"""Reviewed native SQLite reports; capture never changes this map.

Re-registered on 2026-12-05 for darwin-arm64 and linux-amd64 from pull-request
CI run 47515000484 (source commit 6b42b64fc0cccdca1d835d6f2a663c7f1a9e620d,
candidate revision cabcfae811274cd3b322d00f44c3ac928184766d) after the new symaira-core-cli
workspace member changed the root Cargo.toml and the lockfile dependency
closure, and after test_acceptance.py pointed at the new acceptance capture.
Typed verdicts, checked fields and accepted differences are unchanged; Go
observations differ only in capture timestamps and the test_acceptance.py
harness hash. windows-amd64 is retained unchanged as historical evidence:
Windows left the supported platform scope (#459) and no gate replays it.
See docs/rust-port/evidence/frozen-reregistration-20261205.json (previous: docs/rust-port/evidence/frozen-reregistration-20261202.json).
"""

CAPTURES = {'darwin-arm64': {'artifact_id': 15933290093,
                  'manifest': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-candidate-source.json',
                  'manifest_sha256': '195147394cdc92e8241562000024efdbb47d5f710ae21eff7cdac24d49d922d1',
                  'report': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-report.json',
                  'report_sha256': '9b655c0edc11bbf0dcb6725177317214dc610dad4d73126b9d513e4a7d447eac',
                  'source_commit': '6b42b64fc0cccdca1d835d6f2a663c7f1a9e620d',
                  'workflow_run': 47515000484},
 'linux-amd64': {'artifact_id': 15931166027,
                 'manifest': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-candidate-source.json',
                 'manifest_sha256': '195147394cdc92e8241562000024efdbb47d5f710ae21eff7cdac24d49d922d1',
                 'report': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-report.json',
                 'report_sha256': 'bbef8ac332d4da3c4602296b32bb93ddd2673f709088d5f5dbacb07bf1b7ef15',
                 'source_commit': '6b42b64fc0cccdca1d835d6f2a663c7f1a9e620d',
                 'workflow_run': 47515000484},
 'windows-amd64': {'artifact_id': 12328925122,
                   'manifest': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-candidate-source.json',
                   'manifest_sha256': '9d5f9e4fc3e96b96efa811dd91edff161528c9efed59f5a88592d2eb9a799896',
                   'report': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-report.json',
                   'report_sha256': '23d0e2145549e67e74731aef64f747ec431b1e7fc1a7386691b2a25e5698e61f',
                   'source_commit': '71e3c280e51c76afb45ba46d972cd0dc8bb3d44e',
                   'workflow_run': 39560151712}}
