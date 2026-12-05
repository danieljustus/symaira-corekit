# Bundled fonts

Both fonts are licensed under the SIL Open Font License 1.1: commercial use,
embedding in apps, web fonts and print are allowed on every platform.

## Google Sans Flex (wordmark, display, screen titles)

`GoogleSansFlex.ttf` is the unmodified variable font
`GoogleSansFlex[ROND,opsz,slnt,wdth,wght].ttf` from
https://github.com/google/fonts/tree/main/ofl/googlesansflex
(git blob `1d8d8ae5a7c6d0e48312d2a0a478bad92caee73a`,
SHA-256 `a9ac770798857d5e8ac593ced42b22e40a7c08cec98319f92b0eccc2783a77ba`).
Only the file name was shortened; the font data is byte-identical.

License: SIL Open Font License 1.1, see `GoogleSansFlex-OFL.txt`.
"Google", "Google Sans" and "Google Sans Flex" are trademarks of Google LLC,
see `GoogleSansFlex-TRADEMARKS.md`. Symaira uses the original font software
and does not imply any affiliation with or sponsorship by Google.

Do not subset or modify this file: a modified version may not carry the
Google Sans Flex name. Update by replacing it with a newer original release
and the matching license files.

### Web: `GoogleSansFlex.woff2`

Web consumers serve `GoogleSansFlex.woff2` (1,453,120 bytes, SHA-256
`ab6957b7c27c7b6f218854efe3dc7e5060695c8a765153b70ddb997c2f5cddd9`) instead of
the 3.9 MB TTF, with the two license files next to it:

```css
@font-face {
  font-family: "Google Sans Flex";
  src: url("GoogleSansFlex.woff2") format("woff2");
  font-weight: 1 1000;
  font-display: swap;
}
```

It is the same font, not a modified version: the OFL FAQ (section 2) lets a
WOFF2 keep the original name when the font data is unchanged except for WOFF
compression and no altered WOFF metadata is added.
`swift/scripts/encode-web-font.py` therefore applies no WOFF2 table transforms
and writes no metadata block; decoding gives every table byte for byte except
`head`, where only `checkSumAdjustment` and flags bit 11 (the OpenType marker
for lossless WOFF 2.0 compression) change. After replacing the TTF, regenerate
with `uv run swift/scripts/encode-web-font.py` and update the checksum here;
`--check` verifies the committed file and that the pinned encoder reproduces
it byte for byte. A subset (for example Latin only) is a modified version and
may not be named Google Sans Flex, so none is provided. Apps keep using the
TTF; the WOFF2 is excluded from the Swift resource bundle.

## Figtree (all other text: headings, metrics, running text, labels, captions)

`Figtree.ttf` is the unmodified variable font `Figtree[wght].ttf` (weight
axis 300 to 900, version 2.002) from
https://github.com/google/fonts/tree/main/ofl/figtree
(git blob `579e2ab5f30beb21cd0b618dd0796b0fce0eff8e`,
SHA-256 `26ad3db9b31ff7dde67a91ff515d022d2f495cd506590699cf264f0bfe6fb714`).
Only the file name was shortened; the font data is byte-identical.

License: SIL Open Font License 1.1, see `Figtree-OFL.txt`
(Copyright 2022 The Figtree Project Authors, https://github.com/erikdkennedy/figtree).
Do not subset or modify this file; update by replacing it with a newer
original release and the matching license file.
