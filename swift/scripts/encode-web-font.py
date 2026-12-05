#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["fonttools==4.69.1", "brotli==1.2.0"]
# ///
"""Encode the bundled Google Sans Flex TTF as a web WOFF2 without modifying it.

The SIL OFL FAQ (section 2) lets a WOFF/WOFF2 keep the original font name only
when the font data is unchanged except for WOFF compression and WOFF metadata
is omitted or copies the original. This encoder therefore applies no WOFF2
table transforms (glyf/loca/hmtx are stored as-is, Brotli-compressed) and
writes no metadata or private block. Decoding the result must give every table
byte for byte except `head`, where only checkSumAdjustment (recomputed for the
reassembled file) and flags bit 11 (the OpenType marker for lossless WOFF 2.0
compression) may differ.

    uv run swift/scripts/encode-web-font.py           # write GoogleSansFlex.woff2
    uv run swift/scripts/encode-web-font.py --check   # verify the committed file
"""
from __future__ import annotations

import argparse
import hashlib
import io
import struct
import sys
import tempfile
from pathlib import Path

from fontTools.ttLib import TTFont, woff2

FONTS = Path(__file__).resolve().parents[1] / "Sources" / "SymairaTheme" / "Resources" / "Fonts"
TTF = FONTS / "GoogleSansFlex.ttf"
WOFF2 = FONTS / "GoogleSansFlex.woff2"
# head: checkSumAdjustment is bytes 8..11, flags is the uint16 at byte 16.
HEAD_FLAGS_LOSSLESS = 1 << 11


def encode(out: Path) -> None:
    woff2.compress(str(TTF), str(out), transform_tables=())


def problems(candidate: Path) -> list[str]:
    found = []
    data = candidate.read_bytes()
    signature, _flavor, _length, num_tables, _res, _sfnt_size, _comp_size = struct.unpack(">4sLLHHLL", data[:24])
    _major, _minor, meta_offset, meta_length, _orig, priv_offset, priv_length = struct.unpack(">HHLLLLL", data[24:48])
    if signature != b"wOF2":
        found.append("not a WOFF2 file")
    if meta_offset or meta_length or priv_offset or priv_length:
        found.append("WOFF2 metadata or private block present")
    decoded = io.BytesIO()
    woff2.decompress(io.BytesIO(data), decoded)
    original, roundtrip = TTFont(str(TTF)).reader, TTFont(decoded).reader
    if num_tables != len(original.keys()) or set(original.keys()) != set(roundtrip.keys()):
        found.append("table set differs from the TTF")
    for tag in sorted(original.keys()):
        a, b = original[tag], roundtrip[tag] if tag in roundtrip else b""
        if tag == "head" and len(a) == len(b) == 54:
            flags_a, flags_b = struct.unpack(">H", a[16:18])[0], struct.unpack(">H", b[16:18])[0]
            same_rest = a[:8] + a[12:16] + a[18:] == b[:8] + b[12:16] + b[18:]
            if not same_rest or (flags_a | HEAD_FLAGS_LOSSLESS) != flags_b:
                found.append("head differs beyond checkSumAdjustment and flags bit 11")
        elif a != b:
            found.append(f"table {tag} differs from the TTF")
    with tempfile.TemporaryDirectory() as tmp:
        fresh = Path(tmp) / "fresh.woff2"
        encode(fresh)
        if fresh.read_bytes() != data:
            found.append("re-encoding with the pinned encoder gives different bytes")
    return found


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true", help="verify the committed WOFF2 instead of writing it")
    args = ap.parse_args()
    if not args.check:
        encode(WOFF2)
    found = problems(WOFF2)
    for msg in found:
        print(f"FAIL {msg}", file=sys.stderr)
    if found:
        return 1
    digest = hashlib.sha256(WOFF2.read_bytes()).hexdigest()
    print(f"ok {WOFF2.name} {WOFF2.stat().st_size} bytes sha256 {digest}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
