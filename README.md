# tdfiglet

[![ci](https://github.com/arf-io/tdfiglet/actions/workflows/ci.yml/badge.svg)](https://github.com/arf-io/tdfiglet/actions/workflows/ci.yml)

Because your figlet ascii sucks.

![screenshot](https://git.trollforge.org/tdfiglet/plain/screenshot.png)

1198 TheDraw font files are included, holding **3711 fonts** between them — a
`.tdf` file is a chain of sub-fonts, not a single font. All three TheDraw font
types render: colour, block, and outline. Descenders render too, so the tail of
a `Q` and the hook of a `g` are no longer clipped.

## Installation

```
make
sudo make install
```

## Usage

If you're just trying to spam irc `tdfiglet -cm yes hello` will suffice.

```
usage: tdfiglet [options] input

    -f [font] Specify font file used.  Append :n to pick a
              sub-font, e.g. -f tdfonts_org:3
    -n [n]    Select sub-font by index.  Default is 0.
    -L        List the sub-fonts in a font file and exit.
    -j l|r|c  Justify left, right, or center.  Default is left.
    -w n      Set screen width.  Default is 80.
    -c a|m    Color format ANSI or mirc.  Default is ANSI.
    -e u|a    Encode as unicode or ASCII.  Default is unicode.
    -i        Print font details.
    -r        Use random font.
    -v        Warn about characters the font has no glyph for.
    -h        Print usage.
```

### Sub-fonts

Most `.tdf` files contain several fonts. `-L` lists them:

```
$ tdfiglet -L unused-fonts/tdfonts-2.tdf
file: unused-fonts/tdfonts-2.tdf
sub-fonts: 29
   0  Outline       outline  spacing  2  94/94 glyphs
   1  BigOutline    outline  spacing  2  94/94 glyphs
   2  ThickOutline  block    spacing  2  94/94 glyphs
   3  Medium        block    spacing  2  94/94 glyphs
   ...
```

Pick one with `-f name:n` or `-n`:

```
$ tdfiglet -f tdfonts-2:1 hello
```

### Missing glyphs

TheDraw fonts are frequently incomplete, and the raw coverage numbers flatter
them. Counting glyph-table entries against counting *distinct art*, over all
3711 sub-fonts:

| | has a table entry | points at distinct art |
|---|---:|---:|
| uppercase | 99.4% | 99.4% |
| lowercase | 99.5% | **7.3%** |
| digits | 47.9% | 47.8% |
| punctuation | 20.9% | 20.7% |

Most of these are all-caps display fonts: 91.7% of sub-fonts point every
lowercase slot at the matching uppercase glyph, so `a` really is `A`. Only 177
sub-fonts in `fonts/` have all 26 lowercase letters drawn separately. Digits and
punctuation are not aliased this way — what exists there is real, and the rest is
genuinely absent.

Just 299 of 3711 sub-fonts define all 94 ASCII characters. Characters with no
glyph are skipped; use `-v` to be told when that happens, or `-i` to see a
font's coverage before you commit to it.

## Documentation

- [docs/TDF-CLASSIC.md](docs/TDF-CLASSIC.md) — the TheDraw `.TDF` format,
  reverse-engineered and verified against all 3711 bundled sub-fonts. Covers
  the sub-font chain, all three glyph encodings, the outline character table,
  iCE colour, and the corpus anomalies a parser has to survive.
- [docs/TDFUTURE.md](docs/TDFUTURE.md) — draft specification for a successor
  format: Unicode, truecolour and alpha, embedded metadata and per-glyph
  provenance, kerning and stacking order, animation, and raster/video output.
  The implementation profile below describes the features available in this fork.

## TDFuture companion and font conversion

The optional `tdfx` companion implements a tested static TDFuture codec,
classic TDF archival conversion/restoration, FIGlet import, optional baked
TTF/OTF conversion, and ANSI/HTML/PNG rendering. It does not replace the C
renderer or claim to implement the draft's animation/shader pipeline.

```sh
python3 tdfx --help
make test
python3 tdfx convert ./fonts/brndamgx.tdf --all --rle -o ./converted
python3 tdfx render ./converted/0000.tdfx 'HELLO' --profile ansi-truecolor
python3 tdfx restore ./converted/manifest.json -o ./restored.tdf
cmp ./fonts/brndamgx.tdf ./restored.tdf
```

Python 3.10+ is required for the companion, not for the existing C program.
Only PNG and TTF/OTF conversion need optional Pillow/fontTools dependencies.

- [Usage, installation and safety](docs/TDFX.md)
- [Implemented features, wire decisions and deferred work](docs/TDFUTURE-IMPLEMENTATION.md)

## Tests

`make test` renders sample strings with bundled fonts (a colour font in ANSI, mIRC and ASCII output, a block and an outline sub-font, the sub-font list, descenders) and compares the bytes with the files in `tests/golden/`. It also runs the TDFuture test suite with Python 3.10 or newer. Use `make test-classic` to run the C checks on their own.

## Releases

Each push to `main` reads the version from `VERSION`, which continues upstream's numbering (the last upstream tag is 0.5) with an `-arf.N` suffix for this fork. If the tag `v<version>` does not exist yet, the release workflow runs the tests, builds binary archives for Linux and macOS with the fonts, tags the commit and publishes a release with a source archive and SHA-256 files; raise `VERSION` to cut the next one.

## License

This is a fork of [tat3r/tdfiglet](https://github.com/tat3r/tdfiglet) and keeps upstream's licence: the Trollforge copyright notice and conditions at the top of `tdfiglet.c`. Binary archives carry that notice as `COPYRIGHT-NOTICE`.
