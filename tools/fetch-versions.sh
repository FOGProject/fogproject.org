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
#   dev     the newest X.Y.Z tag dev-branch contains, plus the commits since it
#   beta    the highest working-X.Y branch as X.Y.0-beta, plus the commits since the
#           1.6.0 release commit
#   rc      System.php on the highest rc-* branch
# beta and rc are null when that branch does not exist, or has no RC yet.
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

# The time limit turns a stalled connection into a failed lookup.
fetch() { curl -fsS --retry 3 --connect-timeout 15 --max-time 60 "$@"; }
get() { fetch ${auth:+-H "$auth"} "$api/$1"; }

# Every branch and tag as "<sha><tab><ref>", read once. The lookups below use
# the sha: raw.githubusercontent serves a branch NAME from a cache for up to
# 300 s, which can give the file from before the push that started this build.
refs=$(timeout 60 git ls-remote https://github.com/FOGProject/fogproject.git 'refs/heads/*' 'refs/tags/*')

# The commit sha of ref $1. Fails when there is no such ref. An annotated tag
# is an object of its own; git lists the commit it points to as "<ref>^{}".
sha() {
    printf '%s\n' "$refs" | awk -v r="$1" '
        $2 == r { c = c ? c : $1 }
        $2 == r "^{}" { c = $1 }
        END { if (c == "") exit 1; print c }'
}

# The names under $1 (refs/heads/ or refs/tags/) that match the pattern $2,
# highest version last. Prints nothing when there is none.
names() {
    printf '%s\n' "$refs" | awk -v p="$1" 'index($2, p) == 1 { print substr($2, length(p) + 1) }' |
        { grep -E "^$2\$" || true; } | sort -V
}

# "<ahead> <behind>" for head $2 against base $1. The large files[] list is on
# page 1 only, so page 2 keeps the answer small.
compare() {
    get "compare/$1...$2?per_page=1&page=2" |
        jq -er 'if ([.ahead_by, .behind_by] | all(type == "number")) then "\(.ahead_by) \(.behind_by)" else empty end'
}

# beta_base in fog-version.sh: the 1.6.0 release commit, which never moves. A count
# from master dropped at every release (FOGProject/fogproject#3648).
beta_base=e445a422e9512ffe1a8e8ab57490dde1165f7de5

releases=$(get "releases?per_page=100")
stable=$(printf '%s' "$releases" | jq -r '.[] | select((.draft or .prerelease) | not) | .tag_name' |
    grep -E '^[0-9]+\.[0-9]+\.[0-9]+(\.[0-9]+)?$' | sort -V | tail -n1)
case $stable in *.*.*.*) ;; *) stable=$stable.0 ;; esac

# A release tag can exist before dev-branch contains it, so take the newest one
# that is not ahead of dev-branch. Five are enough: only the newest can be new.
dev=""
head=$(sha refs/heads/dev-branch)
for tag in $(names refs/tags/ '[0-9]+\.[0-9]+\.[0-9]+' | tail -n5 | sort -rV); do
    base=$(sha "refs/tags/$tag")
    count=$(compare "$base" "$head")
    if [ "${count#* }" = 0 ]; then dev=$tag.${count% *}; break; fi
done

beta=""
branch=$(names refs/heads/ 'working-[0-9]+\.[0-9]+' | tail -n1)
if [ -n "$branch" ]; then
    head=$(sha "refs/heads/$branch")
    count=$(compare "$beta_base" "$head")
    beta=${branch#working-}.0-beta.${count% *}
fi

rc=""
branch=$(names refs/heads/ 'rc-[0-9]+(\.[0-9]+)+' | tail -n1)
if [ -n "$branch" ]; then
    head=$(sha "refs/heads/$branch")
    source=$(fetch "$raw/$head/packages/web/src/Base/System.php")
    rc=$(printf '%s\n' "$source" |
        sed -n "s/.*define('FOG_VERSION', *'\([0-9A-Za-z.-]*\)').*/\1/p" | grep .)
    # A new rc branch holds the last release until its first RC is stamped.
    # No RC exists yet then, so publish none.
    if printf '%s\n' "$rc" | grep -Eq '^[0-9]+(\.[0-9]+)+$'; then rc=""; fi
fi

# Refuse to publish a value no server could report.
check() { printf '%s\n' "$2" | grep -Eq "^$3\$" || { echo "bad $1 version: '$2'" >&2; exit 1; }; }
check stable "$stable" '[0-9]+(\.[0-9]+){3}'
check dev "$dev" '[0-9]+(\.[0-9]+){3}'
check beta "$beta" '([0-9]+\.[0-9]+\.0-beta\.[0-9]+)?'
check rc "$rc" '([0-9]+(\.[0-9]+)+-RC-[0-9]+)?'

mkdir -p "$root/static"
jq -n --arg generated "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
    --arg stable "$stable" --arg dev "$dev" --arg beta "$beta" --arg rc "$rc" '
    def orNull: if . == "" then null else . end;
    {generated: $generated, stable: $stable, dev: $dev, beta: ($beta | orNull), rc: ($rc | orNull)}' \
    > "$root/static/versions.json"
cat "$root/static/versions.json"
