#!/usr/bin/env bash
#
# Upload example data files to the main release and print their _REGISTRY hashes
# for muse/data/__init__.py.
#
# Usage: ./upload_data.sh file1.zarr.zip file2.tar.gz ...
#        ./upload_data.sh --release 0.4.0   (at a muse release whose data changed: copy every main file
#                                            to a new v0.4.0 release, then set _DATA_RELEASE in muse)

set -euo pipefail

REPO=${REPO:-LM-SAL/muse-data}

if [ "${1:-}" = "--release" ]; then
    version=${2:?usage: $0 --release <muse version, e.g. 0.4.0>}
    version=${version#v}
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    gh release download main --repo "$REPO" --dir "$tmp"
    gh release create "v$version" "$tmp"/* --repo "$REPO" \
        --title "Example data for muse $version" \
        --notes "The example data muse $version downloads. Never changed after the release."
    exit 0
fi

if [ $# -eq 0 ]; then
    echo "usage: $0 <file> [<file> ...] | --release <version>" >&2
    exit 1
fi

gh release upload main "$@" --repo "$REPO" --clobber

for f in "$@"; do
    echo "$(basename "$f"): sha256:$(shasum -a 256 "$f" | cut -d' ' -f1)"
done
