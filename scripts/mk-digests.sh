#!/bin/bash

set -euo pipefail

HELP="\
this script will generate a digest file for each file given as an argument on the command line

you can set the digest algorithm by setting the DIGEST_WIDTH environment variable, e.g.:

  $ DIGEST_WIDTH=256 ./scripts/mk-digests.sh file1 file2 file3

  we use 256 by default.
"

DIGEST_WIDTH="${DIGEST_WIDTH:-256}"
DIGEST_EXT="sha${DIGEST_WIDTH}"

# cd $(@D); shasum -a 256 $(<F) > $(@F); shasum -a 256 -c $(@F)

if [[ $# -eq 0 ]]; then
		echo "$HELP" >&2
		exit 1
fi

[[ -n "${DEBUG_MK_DIGESTS:-}" ]] && set -x

for file in "$@"; do
  echo "Generating digest for $file"          # $file = "a/b/foo.exe"
  (
    dir="$(dirname "$file")"                  # dir = "a/b"
    cd "$dir" || die "failed to cd to dir"    # i swear, shellcheck made me

    base="$(basename "$file")"                # "foo.exe"
    digest="${base}.${DIGEST_EXT}"            # "foo.exe.sha256"

    shasum -a 256 "$base" > "$digest"         # generate the digest file
    shasum -a 256 -c "$digest"                # verify the digest file
  )
done
