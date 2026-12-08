"""Reviewed native SQLite reports; capture never changes this map.

Re-registered on 2026-12-08 for darwin-arm64 and linux-amd64 from pull-request
CI run 48129765554 (source commit 020ef9560b7d6c5aeae9c89ac407f8951baf9008,
candidate revision ff416ea89c1f6f5e3e9d59f3f72f0e3a6ab5923b) after the serde_json 1.0.157
requirement changed the root Cargo.toml and the lockfile dependency closure,
and after test_acceptance.py pointed at the new acceptance capture.
Typed verdicts, checked fields and accepted differences are unchanged; Go
observations differ only in capture timestamps and the test_acceptance.py
harness hash. windows-amd64 is retained unchanged as historical evidence:
Windows left the supported platform scope (#459) and no gate replays it.
See docs/rust-port/evidence/frozen-reregistration-20261208.json (previous: docs/rust-port/evidence/frozen-reregistration-20261205.json).
"""

CAPTURES = {'darwin-arm64': {'artifact_id': 16201851517,
                  'manifest': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-candidate-source.json',
                  'manifest_sha256': 'bc0ce90a0e569f677ba9e3da1b17f55623884ff31a02176c91acd7e7a6d1beda',
                  'report': 'testdata/rust-port/sqlite/frozen-v1/darwin-arm64/sqlite-native-report.json',
                  'report_sha256': 'e1ead8455041524652e7a5616a77cd8c63b8b585718e78ea5eb1d4c89786ff96',
                  'source_commit': '020ef9560b7d6c5aeae9c89ac407f8951baf9008',
                  'workflow_run': 48129765554},
 'linux-amd64': {'artifact_id': 16199567283,
                 'manifest': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-candidate-source.json',
                 'manifest_sha256': 'bc0ce90a0e569f677ba9e3da1b17f55623884ff31a02176c91acd7e7a6d1beda',
                 'report': 'testdata/rust-port/sqlite/frozen-v1/linux-amd64/sqlite-native-report.json',
                 'report_sha256': '4ea6cfcb192ec1026293caa5e375a08a9b5e96141ebd3bab0670fa35839ccc54',
                 'source_commit': '020ef9560b7d6c5aeae9c89ac407f8951baf9008',
                 'workflow_run': 48129765554},
 'windows-amd64': {'artifact_id': 12328925122,
                   'manifest': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-candidate-source.json',
                   'manifest_sha256': '9d5f9e4fc3e96b96efa811dd91edff161528c9efed59f5a88592d2eb9a799896',
                   'report': 'testdata/rust-port/sqlite/frozen-v1/windows-amd64/sqlite-native-report.json',
                   'report_sha256': '23d0e2145549e67e74731aef64f747ec431b1e7fc1a7386691b2a25e5698e61f',
                   'source_commit': '71e3c280e51c76afb45ba46d972cd0dc8bb3d44e',
                   'workflow_run': 39560151712}}
