#!/bin/sh
# Render sample strings with bundled fonts and compare the bytes with the
# output stored in tests/golden/. A change in the font decoder, the colour
# handling or the text layout shows up as a difference.
#
# usage: tests/golden.sh [path to tdfiglet]    (default: ./tdfiglet)
# To accept an intended change, run it with REGENERATE=1 and review the diff.

set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
bin=${1:-$root/tdfiglet}
golden=$root/tests/golden
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

# Paths in the arguments are relative to the repository root.
cd "$root"

failed=0
run() { # run <name> <tdfiglet arguments...>
	name=$1
	shift
	if ! "$bin" "$@" > "$out/$name" 2> "$out/$name.err"; then
		echo "FAIL $name: tdfiglet exited with an error" >&2
		cat "$out/$name.err" >&2
		failed=$((failed + 1))
		return
	fi
	if [ -s "$out/$name.err" ]; then
		echo "FAIL $name: unexpected output on stderr" >&2
		cat "$out/$name.err" >&2
		failed=$((failed + 1))
		return
	fi
	if [ "${REGENERATE:-0}" = 1 ]; then
		cp "$out/$name" "$golden/$name"
		echo "wrote $name"
	elif cmp -s "$out/$name" "$golden/$name"; then
		echo "ok   $name"
	else
		echo "FAIL $name: output differs from tests/golden/$name" >&2
		cmp "$out/$name" "$golden/$name" >&2 || true
		failed=$((failed + 1))
	fi
}

export LC_ALL=C

# colour font: ANSI colours with Unicode, mIRC colours, ASCII only
run colour-ansi   -f fonts/1911.tdf Nocturne
run colour-mirc   -c m -f fonts/1911.tdf Nocturne
run colour-ascii  -e a -f fonts/1911.tdf Nocturne
# block and outline sub-fonts of one file, and the sub-font listing
run block         -f unused-fonts/tdfonts-2.tdf -n 3 Nocturne
run outline       -f unused-fonts/tdfonts-2.tdf -n 0 Nocturne
run list          -L unused-fonts/tdfonts-2.tdf
# descender mark: the tails of g, j, p, q and y
run descender     -e a -c m -f fonts/fraktur.tdf gjpqy
run info          -i -f fonts/1911.tdf Nocturne

if [ "$failed" -ne 0 ]; then
	echo "$failed golden check(s) failed" >&2
	exit 1
fi
echo "all golden checks passed"
