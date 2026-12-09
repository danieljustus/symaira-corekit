"""Reviewed native SQLite reports; capture never changes this map.

Re-registered on 2026-12-09 for darwin-arm64 and linux-amd64 from pull-request
CI run 48201033918 (source commit d6e0fc28f6522103a8459fa65740dc6c4351dd67,
candidate revision 6f744d58d81754af3a7ad65574b687ebb9c0a97e) after the serde 1.0.230 requirement
(1.0.229 was yanked) changed the root Cargo.toml and the lockfile dependency closure,
and after test_acceptance.py pointed at the new acceptance capture.
Typed verdicts, checked fields and accepted differences are unchanged; Go
observations differ only in capture timestamps and the test_acceptance.py
harness hash. windows-amd64 is retained unchanged as historical evidence:
Windows left the supported platform scope (#459) and no gate replays it.
See docs/rust-port/evidence/frozen-reregistration-20261209.json (previous: docs/rust-port/evidence/frozen-reregistration-20261208.json).
"""

CAPTURES = {'darwin-arm64': {'artifact_id': 16237364160,
                  'manifest': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-candidate-source.json',
                  'manifest_sha256': '3484ef1c2e8ac83880a1bccecf302d91eae9a5fe03ffa531fe2a3ba5cbd837ea',
                  'report': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-report.json',
                  'report_sha256': 'af5a2a1d16a78231bda3ddc125c1f88e9d4c6852293d94b2524824afee5887df',
                  'source_commit': 'd6e0fc28f6522103a8459fa65740dc6c4351dd67',
                  'workflow_run': 48201033918},
 'linux-amd64': {'artifact_id': 16235208095,
                 'manifest': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-candidate-source.json',
                 'manifest_sha256': '3484ef1c2e8ac83880a1bccecf302d91eae9a5fe03ffa531fe2a3ba5cbd837ea',
                 'report': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-report.json',
                 'report_sha256': 'f0dea7a599ab071ab99215ae3ef9ded8fe3371a40bb2b47c7b6c73638974fdc9',
                 'source_commit': 'd6e0fc28f6522103a8459fa65740dc6c4351dd67',
                 'workflow_run': 48201033918},
 'windows-amd64': {'artifact_id': 12328925122,
                   'manifest': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-candidate-source.json',
                   'manifest_sha256': '9d5f9e4fc3e96b96efa811dd91edff161528c9efed59f5a88592d2eb9a799896',
                   'report': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-report.json',
                   'report_sha256': '23d0e2145549e67e74731aef64f747ec431b1e7fc1a7386691b2a25e5698e61f',
                   'source_commit': '71e3c280e51c76afb45ba46d972cd0dc8bb3d44e',
                   'workflow_run': 39560151712}}
