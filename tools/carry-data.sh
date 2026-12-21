#!/usr/bin/env bash
# Carry minecraft-data's files into this repository, from one commit of a minecraft-data clone.
#
# Upstream, `minecraft-data/` is a git submodule. npm installs a GitHub dependency from a tarball,
# and a tarball has no submodules, so this fork checks the files in instead. This script does that
# copy, so it is never done by hand and always matches one named commit.
#
# Usage: tools/carry-data.sh <path to a minecraft-data clone> <ref>
#   e.g. tools/carry-data.sh ../minecraft-data v3.120.0-lantern.1
#
# What it does, run from anywhere:
#   1. Replaces minecraft-data/README.md, data/, doc/ and schemas/ with that commit's, the four paths
#      this fork has always carried (files gone from the commit are removed here too).
#   2. Regenerates data.js (it lists every data file, so a new version or file changes it).
#   3. Regenerates index.d.ts from the schemas and the feature list, if the dev dependencies are installed
#      (`npm install`); otherwise it says so and leaves index.d.ts alone.
# It commits nothing. Check `git status`, run `npm test`, and commit, naming the commit it printed.

set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: $0 <path to a minecraft-data clone> <ref>" >&2
  exit 2
fi

clone=$1
ref=$2
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
carried=(README.md data doc schemas)

# Resolve the ref to a full commit first, so a typo fails before anything is touched.
commit=$(git -C "$clone" rev-parse --verify --quiet "$ref^{commit}") || {
  echo "error: '$ref' is not a commit in $clone" >&2
  exit 1
}

# Read the files from git, not from the clone's checkout, so whatever branch it is on doesn't matter.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git -C "$clone" archive --format=tar "$commit" "${carried[@]}" | tar -x -C "$tmp"

for path in "${carried[@]}"; do
  rm -rf "${root:?}/minecraft-data/$path"
  mv "$tmp/$path" "$root/minecraft-data/$path"
done

cd "$root"
node bin/generate_data.js

if [ -d node_modules/json-schema-to-typescript ]; then
  node typings/generate-typings.js
else
  echo "note: dev dependencies not installed, index.d.ts not regenerated (run npm install, then this again)" >&2
fi

echo "Carried minecraft-data $commit ($ref)."
git status --short -- minecraft-data data.js index.d.ts
