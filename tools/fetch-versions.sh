#!/bin/sh
# Writes static/versions.json: the newest version of each FOG branch, so a FOG
# server can check for updates with one GET and no PHP service.
#
#   {"generated":"...","stable":"1.8.1.30","dev":"1.8.1.863",
#    "beta":"1.9.0-beta.1898","rc":null}
#
# Each value is what a server on that branch reports (.githooks/lib/fog-version.sh
# in FOGProject/fogproject):
#   stable  the highest X.Y.Z or X.Y.Z.N release, with .0 added to a three-part tag
#   dev     the release in dev-branch's System.php, plus the commits since it
#   beta    the highest working-X.Y branch as X.Y.0-beta, plus the commits since master
#   rc      System.php on the highest rc-* branch
# beta and rc are null when that branch does not exist.
#
# The file is as old as the last build, so a server can be NEWER than it. Compare
# by order; "not equal" does not mean "out of date".
#
# Any failed lookup stops the build, and the last published file stays up.
#
# Usage: sh tools/fetch-versions.sh [repo-root]
# GITHUB_TOKEN is optional; it only raises the API rate limit.
set -eu
root=${1:-.}
api=https://api.github.com/repos/FOGProject/fogproject
raw=https://raw.githubusercontent.com/FOGProject/fogproject
auth=""
[ -n "${GITHUB_TOKEN:-}" ] && auth="Authorization: Bearer $GITHUB_TOKEN"

get() { curl -fsS --retry 3 ${auth:+-H "$auth"} "$api/$1"; }

# "<ahead> <behind>" for head $2 against base $1. The large files[] list is on
# page 1 only, so page 2 keeps the answer small.
compare() { get "compare/$1...$2?per_page=1&page=2" | jq -er '"\(.ahead_by) \(.behind_by)"'; }

# The FOG_VERSION committed on branch $1.
source_version() {
    curl -fsS --retry 3 "$raw/$1/packages/web/src/Base/System.php" |
        sed -n "s/.*define('FOG_VERSION', *'\([0-9A-Za-z.-]*\)').*/\1/p" | grep .
}

# The highest branch named $1X.Y (or $1X.Y.Z), or nothing.
highest_branch() {
    # "|| return" so a failed lookup is never read as "no such branch".
    refs=$(get "git/matching-refs/heads/$1") || return 1
    printf '%s' "$refs" | jq -r '.[].ref | ltrimstr("refs/heads/")' |
        { grep -E "^$1[0-9]+(\.[0-9]+)+\$" || true; } | sort -V | tail -n1
}

releases=$(get "releases?per_page=100")
stable=$(printf '%s' "$releases" | jq -r '.[] | select((.draft or .prerelease) | not) | .tag_name' |
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?$' | sort -V | tail -n1)
case $stable in *.*.*.*) ;; *) stable=$stable.0 ;; esac

base=$(source_version dev-branch | cut -d. -f1-3)
# Count from the release tag when dev-branch contains it, else from master.
count=$(compare "$base" dev-branch 2>/dev/null) || count="x x"
[ "${count#* }" = 0 ] || count=$(compare master dev-branch)
dev=$base.${count% *}

beta=""
branch=$(highest_branch working-)
if [ -n "$branch" ]; then
    count=$(compare master "$branch")
    beta=${branch#working-}.0-beta.${count% *}
fi

rc=""
branch=$(highest_branch rc-)
[ -z "$branch" ] || rc=$(source_version "$branch")

# Refuse to publish a value no server could report.
printf '%s\n' "$stable" "$dev" | grep -Evq '^[0-9]+(\.[0-9]+){3}$' && { echo "bad version: $stable / $dev" >&2; exit 1; }

mkdir -p "$root/static"
jq -n --arg generated "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --arg stable "$stable" --arg dev "$dev" --arg beta "$beta" --arg rc "$rc" '
    def orNull: if . == "" then null else . end;
    {generated: $generated, stable: $stable, dev: $dev, beta: ($beta | orNull), rc: ($rc | orNull)}' \
    > "$root/static/versions.json"
cat "$root/static/versions.json"
