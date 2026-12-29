#!/bin/sh
# Makes dist/PackLeader-<version>.zip from the last commit, ready for a release page.
set -e
cd "$(dirname "$0")/.."
version=$(sed -n 's/^## Version: //p' PackLeader/PackLeader.toc)
mkdir -p dist
git archive --format=zip --output="dist/PackLeader-$version.zip" --prefix=PackLeader/ --add-file=LICENSE HEAD:PackLeader
echo "dist/PackLeader-$version.zip"
