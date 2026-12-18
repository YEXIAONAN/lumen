#!/bin/sh
# Build the current platform with a truthful version; do not publish or fetch tags.
set -eu
lumen_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$lumen_root"
lumen_version=$(sh ./scripts/version.sh)
lumen_filename=lumen
if [ "$(go env GOOS)" = windows ]; then lumen_filename=lumen.exe; fi
lumen_output=${OUTPUT_FILE:-"$lumen_root/$lumen_filename"}
mkdir -p "$(dirname -- "$lumen_output")"
lumen_temporary=$(mktemp "$lumen_output.tmp.XXXXXX")
trap 'rm -f "$lumen_temporary"' 0
trap 'exit 1' 1 2 15
printf 'Building Lumen %s → %s\n' "$lumen_version" "$lumen_output"
CGO_ENABLED=0 go build -trimpath \
    -ldflags="-X lumen/internal/buildinfo.Version=$lumen_version" \
    -o "$lumen_temporary" ./cmd/lumen
chmod 755 "$lumen_temporary"
mv -f "$lumen_temporary" "$lumen_output"
