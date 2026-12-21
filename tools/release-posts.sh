#!/bin/sh
# Writes a news post for each named FOG release that has none yet.
#
# Usage: sh tools/release-posts.sh [repo-root]
# Prints the path of each post it writes; writes nothing if all exist.
#
# A named release is a tag like 1.9.0 or 1.9.0-RC-1. Build tags such as
# 1.8.1.30 (the monthly stable builds) get no post, as on the old Ghost blog.
# Only releases published after SINCE count: older ones already have their
# Ghost post under a hand-picked slug (fog-1-8-0-rle, for example).
#
# The post body is the GitHub release body, so the release notes are what
# readers see. Edit the post file afterwards to change it.
# GITHUB_TOKEN is optional; it only raises the API rate limit.
# SINCE can be set to an earlier time to try the script on old releases in a
# scratch copy; leave it alone in the workflow.
set -eu
root=${1:-.}
SINCE=${SINCE:-2026-12-21T00:00:00Z}
api=https://api.github.com/repos/FOGProject/fogproject/releases?per_page=100
auth=""
[ -n "${GITHUB_TOKEN:-}" ] && auth="Authorization: Bearer $GITHUB_TOKEN"

# Fetch first: in a pipeline, sh would hide a curl failure behind the loop.
rels=$(curl -fsS ${auth:+-H "$auth"} "$api")
printf '%s' "$rels" | jq -c --arg since "$SINCE" '
    .[]
    | select(.draft | not)
    | select(.published_at > $since)
    | select(.tag_name | test("^[0-9]+\\.[0-9]+\\.[0-9]+(-RC-[0-9]+)?$"))' |
while IFS= read -r rel; do
    tag=$(printf '%s' "$rel" | jq -r .tag_name)
    # 1.9.0 -> fog-1-9-0-released; 1.9.0-RC-1 -> fog-1-9-0-rc-1-released
    slug="fog-$(printf '%s' "$tag" | tr 'A-Z.' 'a-z-')-released"
    post="$root/content/news/$slug.md"
    # Any file with this slug counts, .md or an imported .html.
    for f in "$root/content/news/$slug".*; do [ -e "$f" ] && continue 2; done
    tmp="$post.tmp"
    printf '%s' "$rel" | jq -r --arg slug "$slug" '
        "---\n"
        + "title: " + ("FOG " + .tag_name + " Released" | tojson) + "\n"
        + "slug: " + ($slug | tojson) + "\n"
        + "date: " + (.published_at | tojson) + "\n"
        + "authors: [\"FOG Project\"]\n"
        + "release: " + (.tag_name | tojson) + "\n"
        + "---\n"
        # Escape Hugo shortcode markers, so release notes that mention one
        # show it as text instead of breaking every later build.
        + ((.body // "") | gsub("{{<"; "{{</*") | gsub(">}}"; "*/>}}")
                         | gsub("{{%"; "{{%/*") | gsub("%}}"; "*/%}}")) + "\n\n"
        + "Full release notes: <" + .html_url + ">\n"' > "$tmp"
    # Move into place only when complete; a partial file would be skipped forever.
    mv "$tmp" "$post"
    echo "$post"
done
