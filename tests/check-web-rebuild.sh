#!/bin/sh
set -eu

out=${1:?usage: check-web-rebuild.sh WASM_OUTPUT}
target=$(make -s --no-print-directory -C "$out" printvars PKG=OPENTTD VARS=TARGET_DIR |
	sed -n 's/^TARGET_DIR=//p')
data="$out/images/openttd/openttd.data"
test -f "$data"

probe=$(mktemp "${target:?}/etc/fonts/openttd-preload.XXXXXXXX")
trap 'rm -f "$probe"' EXIT
marker=${probe##*/}
printf '%s\n' "$marker" > "$probe"
make -C "$out" openttd-rebuild
if ! LC_ALL=C grep -aFq "$marker" "$data"; then
	echo "Rebuilt openttd.data is missing the new font configuration file" >&2
	exit 1
fi

rm -f "$probe"
make -C "$out" openttd-rebuild
test -s "$data"
if LC_ALL=C grep -aFq "$marker" "$data"; then
	echo "Rebuilt openttd.data still contains the removed font configuration file" >&2
	exit 1
fi
