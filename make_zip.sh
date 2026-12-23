#!/bin/bash
# Usage: ./make_zip.sh <image dir> <name>
# Packs boot, vendor_boot, dtbo, system_dlkm and vendor_dlkm into one recovery zip.
set -euo pipefail
[ $# = 2 ] || { sed -n "2,3p" "$0"; exit 1; }
here=$(cd "$(dirname "$0")" && pwd); images=$(cd "$1" && pwd); name=$2
[[ $name =~ ^[A-Za-z0-9._-]+$ ]] || { echo "Use only letters, digits, dot, dash and underscore in the name."; exit 1; }
out=$PWD/peridot-$name-recovery.zip; work=$(mktemp -d); trap "rm -rf \"$work\"" EXIT
cp -r "$here"/{META-INF,LICENSE,tools} "$work"/
sed "s/@NAME@/$name/" "$here/anykernel.sh" > "$work/anykernel.sh"
for p in boot vendor_boot dtbo system_dlkm vendor_dlkm; do cp "$images/$p.img" "$work/"; done
cd "$work"; sha256sum *.img > SHA256SUMS
rm -f "$out"; zip -qr -6 "$out" .; unzip -tq "$out"
echo "$out"
