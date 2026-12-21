#!/bin/sh
# Writes data/release.json for the download page: the latest FOGProject/fogproject
# release tag, its date, and the md5/sha1 of GitHub's tarball for that tag.
# This replaces the old server-side download.php, whose checksums were the
# same GitHub tarball hashes (checked 2026-12-21 against 1.8.1.30).
#
# Usage: sh tools/fetch-release.sh [repo-root]
# GITHUB_TOKEN is optional; it only raises the API rate limit.
set -eu
root=${1:-.}
api=https://api.github.com/repos/FOGProject/fogproject
auth=""
[ -n "${GITHUB_TOKEN:-}" ] && auth="Authorization: Bearer $GITHUB_TOKEN"

json=$(curl -fsS ${auth:+-H "$auth"} "$api/releases/latest")
tag=$(printf '%s' "$json" | jq -er .tag_name)
published=$(printf '%s' "$json" | jq -er .published_at)

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
curl -fsSL ${auth:+-H "$auth"} "$api/tarball/$tag" -o "$tmp"
md5=$(md5sum "$tmp" | cut -d' ' -f1)
sha1=$(sha1sum "$tmp" | cut -d' ' -f1)

mkdir -p "$root/data"
jq -n --arg tag "$tag" --arg published "$published" --arg md5 "$md5" --arg sha1 "$sha1" \
    '{tag: $tag, published: $published, md5: $md5, sha1: $sha1}' > "$root/data/release.json"
echo "release $tag ($published) md5 $md5"
